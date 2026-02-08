//
//  WPBluetoothUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/31.
//

#import "WPBluetoothUtil.h"
#import <CoreBluetooth/CoreBluetooth.h>
#import "WPParseDataUtil.h"
#import "WPCryptoUtil.h"
#import "WPAESUtil.h"

#define UUID_NETWORK_SERVICE          @"0000fd32-0000-1000-8000-00805f9b34fb"
#define UUID_NETWORK_READ_CHAR        @"00002a02-0000-1000-8000-00805f9b34fb"
#define UUID_NETWORK_WRITE_CHAR       @"00002a03-0000-1000-8000-00805f9b34fb"
#define UUID_COMMUNICATION_SERVICE    @"00000004-164c-4b74-bd43-4372ea5dba32"
#define UUID_COMMUNICATION_WRITE_CHAR @"00000001-164c-4b74-bd43-4372ea5dba32"
#define UUID_COMMUNICATION_READ_CHAR  @"00000003-164c-4b74-bd43-4372ea5dba32"

@interface WPBluetoothUtil ()<CBCentralManagerDelegate, CBPeripheralDelegate>
{
    CBManagerState _managerState;
    NSInteger _type; //1 配网模式  2 普通模式
    NSString *_deviceSN; //已绑定设备的SN 普通模式 做匹配作用
    BOOL _isScanning;
}
@property (nonatomic, strong) CBCentralManager *centralManager;
@property (nonatomic, strong) CBPeripheral *connectedPeripheral;
@property (nonatomic, strong) NSMutableArray *deviceArr;
@property (nonatomic, strong) CBCharacteristic *writeCharacteristic;
@property (nonatomic, strong) CBCharacteristic *readCharacteristic;

@end

@implementation WPBluetoothUtil

#pragma mark - 生命周期

+ (instancetype)sharedUtil
{
    static WPBluetoothUtil *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
        sharedInstance.centralManager = [[CBCentralManager alloc] initWithDelegate:sharedInstance
                                                                              queue:dispatch_get_main_queue()
                                                                            options:@{CBCentralManagerOptionShowPowerAlertKey: @YES}];
        sharedInstance->_isScanning = NO;
    });
    return sharedInstance;
}

- (instancetype)init
{
    static BOOL initialized = NO;
    NSAssert(!initialized, @"请使用+sharedUtil获取单例实例，禁止手动init");
    if (self = [super init]) {
        initialized = YES;
    }
    return self;
}

#pragma mark - 公开方法
/// 检测蓝牙状态
- (void)checkBluetoothWithType:(NSInteger)type deviceSN:(NSString *)deviceSN
{
    _type = type;
    if (type == 2) {
        _deviceSN = deviceSN;
    }
    self.deviceArr = [NSMutableArray array];
    if (_managerState != CBManagerStatePoweredOn) {
        [self showBluetoothSettingTip];
    }else{
        [self startScanWithType:type];
    }
}

///开始扫描设备
- (void)startScanWithType:(NSInteger)type
{
    self.connectedPeripheral = nil;
    self.writeCharacteristic = nil;
    self.readCharacteristic = nil;
    self->_isScanning = YES;
    [self.deviceArr removeAllObjects];
    if (type == 1) {
        [self.centralManager scanForPeripheralsWithServices:@[[CBUUID UUIDWithString:UUID_NETWORK_SERVICE]] options:nil];
    }else{
        [self.centralManager scanForPeripheralsWithServices:@[[CBUUID UUIDWithString:UUID_COMMUNICATION_SERVICE]] options:nil];
    }
    
}
///停止扫描
- (void)stopScan
{
    [self.centralManager stopScan];
    self->_isScanning = NO;
    WPLog(@"蓝牙扫描已停止");
}
///连接设备
- (void)connectDeviceWithPeripheral:(CBPeripheral *)peripheral
{
    [self.centralManager stopScan];
    self.connectedPeripheral = peripheral;
    self.connectedPeripheral.delegate = self;
    [self.centralManager connectPeripheral:peripheral options:nil];
}

///设置wifi
- (void)setDeviceWifiWithPeripheral:(CBPeripheral *)peripheral did:(NSString*)did wifiSSId:(NSString*)wifiSSId wifiPwd:(NSString*)wifiPwd uid:(NSString*)uid
{
    self.connectedPeripheral = peripheral;
    self.connectedPeripheral.delegate = self;
    [self sendSetWiFiDataWithSSID:wifiSSId pwd:wifiPwd did: did uid: uid];
}


///写入数据给外设
- (void)writeData:(NSData *)data toCharacteristic:(CBCharacteristic *)characteristic
{
    [self.connectedPeripheral writeValue:data
                        forCharacteristic:characteristic
                                     type:CBCharacteristicWriteWithResponse];
}

#pragma mark - CBCentralManagerDelegate

- (void)centralManagerDidUpdateState:(CBCentralManager *)central
{
    //记录一下当前中心管理器连接状态
    _managerState = central.state;
    switch (central.state) {
        case CBManagerStatePoweredOn:
            WPLog(@"蓝牙已开启，开始扫描设备");
            break;
        case CBManagerStatePoweredOff:
            WPLog(@"蓝牙未开启");
            [self showBluetoothSettingTip];
            break;
        case CBManagerStateUnsupported:
            WPLog(@"设备不支持蓝牙");
            [MBProgressHUD showTips:@"Not Support Bluetooth"];
            break;
        case CBManagerStateUnauthorized:
            WPLog(@"蓝牙权限未授权");
            [self showBluetoothSettingTip];
            break;
        case CBManagerStateResetting:
            WPLog(@"蓝牙正在重置");
            break;
        case CBManagerStateUnknown:
            WPLog(@"蓝牙状态未知");
            break;
        default:
            WPLog(@"蓝牙不可用，状态：%ld", (long)central.state);
            break;
    }
}

- (void)centralManager:(CBCentralManager *)central
 didDiscoverPeripheral:(CBPeripheral *)peripheral
     advertisementData:(NSDictionary<NSString *, id> *)advertisementData
                  RSSI:(NSNumber *)RSSI
{

    WPLog(@"发现设备：%@ - RSSI: %@ - advertisementData: %@", peripheral.name, RSSI, advertisementData);
    
    if (_type == 2 && advertisementData[@"kCBAdvDataLocalName"]!=nil) {
        if ([_deviceSN isEqualToString:advertisementData[@"kCBAdvDataLocalName"]]) {
            [self connectDeviceWithPeripheral:peripheral];
        }
    }else{
        NSDictionary<CBUUID *, NSData *> *advData = [WPBluetoothUtil parseServiceDataFromAdvertisementData:advertisementData];
        if (advData.count > 0) {
            for (CBUUID *uuid in advData) {
                NSData *data = advData[uuid];
                WPLog(@"UUID: %@, Data: %@", uuid, [self hexStringFromData:data]);
                NSString *advDataStr = [[NSString alloc] initWithData:data encoding:NSASCIIStringEncoding];
                WPLog(@"advDataStr-----%@", advDataStr);
                if (WPStrIsNotEmpty(advDataStr)) {
                    if ([advDataStr containsString:@"blk"] && advertisementData[@"kCBAdvDataLocalName"]!=nil) {
                        NSArray *strArr = [advDataStr componentsSeparatedByString:@"-"];
                        
                        if (strArr.count > 2) {
                            NSString *macAddr = [self formatMacCodeToStandard:strArr.lastObject];
                            NSDictionary *device = @{
                                @"deviceName": advertisementData[@"kCBAdvDataLocalName"]==nil?@"":advertisementData[@"kCBAdvDataLocalName"],
                                @"deviceServiceName": advDataStr,
                                @"macAddress": macAddr,
                                @"peripheral": peripheral
                            };
                            [self.deviceArr addObject:device];
                        }
                    }
                }
            }
            if (self.deviceArr.count > 0) {
                if ([self.delegate respondsToSelector:@selector(wpBluetoothUtilDelegateWithScanDevices:)]) {
                    [self.delegate wpBluetoothUtilDelegateWithScanDevices:self.deviceArr];
                }
            }
        }
    }
    
}

- (void)centralManager:(CBCentralManager *)central didConnectPeripheral:(CBPeripheral *)peripheral
{
    WPLog(@"已连接设备：%@", peripheral.name);
    if ([self.delegate respondsToSelector:@selector(wpBluetoothUtilDelegateWithConnectDeviceSuccess:)]) {
        [self.delegate wpBluetoothUtilDelegateWithConnectDeviceSuccess:YES];
    }
    if (_type == 1) {
        ///配网服务
        [peripheral discoverServices: @[[CBUUID UUIDWithString:UUID_NETWORK_SERVICE]]];
    }else{
        ///普通服务
        [peripheral discoverServices: @[[CBUUID UUIDWithString:UUID_COMMUNICATION_SERVICE]]];
    }
    
}

#pragma mark - CBPeripheralDelegate
- (void)peripheral:(CBPeripheral *)peripheral didDiscoverServices:(NSError *)error
{
    for (CBService *service in peripheral.services) {
        ///配网服务
        if ([service.UUID isEqual:[CBUUID UUIDWithString:UUID_NETWORK_SERVICE]]) {
            WPLog(@"发现配网服务：%@", service.UUID);
            NSArray *targetChars = @[
                [CBUUID UUIDWithString:UUID_NETWORK_READ_CHAR],
                [CBUUID UUIDWithString:UUID_NETWORK_WRITE_CHAR]
            ];
            [peripheral discoverCharacteristics:targetChars forService:service];
            break;
        }
        ///普通服务
        else if ([service.UUID isEqual:[CBUUID UUIDWithString:UUID_COMMUNICATION_SERVICE]]) {
            WPLog(@"发现普通服务：%@", service.UUID);
            break;
        }
    }
}

- (void)peripheral:(CBPeripheral *)peripheral
didDiscoverCharacteristicsForService:(CBService *)service
             error:(NSError *)error
{
    for (CBCharacteristic *characteristic in service.characteristics) {
        
        ///配网服务
        if ([service.UUID isEqual:[CBUUID UUIDWithString:UUID_NETWORK_SERVICE]]) {
            WPLog(@"发现配网特征：%@", characteristic.UUID);
            if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:UUID_NETWORK_WRITE_CHAR]]) {
                self.writeCharacteristic = characteristic;
                [self sendHandshakeData];
            }else if([characteristic.UUID isEqual:[CBUUID UUIDWithString:UUID_NETWORK_READ_CHAR]]) {
                self.readCharacteristic = characteristic;
            }
        }
        ///普通服务
        else if ([service.UUID isEqual:[CBUUID UUIDWithString:UUID_COMMUNICATION_SERVICE]]){
            WPLog(@"发现普通特征：%@", characteristic.UUID);
            if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:UUID_COMMUNICATION_WRITE_CHAR]]) {
                self.writeCharacteristic = characteristic;
                [self sendHeartData];
            }else if([characteristic.UUID isEqual:[CBUUID UUIDWithString:UUID_COMMUNICATION_READ_CHAR]]) {
                self.readCharacteristic = characteristic;
            }
        }
    }
}

- (void)peripheral:(CBPeripheral *)peripheral
didWriteValueForCharacteristic:(CBCharacteristic *)characteristic
             error:(NSError *)error
{
    if (error) {
        WPLog(@"❌ 写入数据失败：%@", error.localizedDescription);
    } else {
        WPLog(@"✅ 写入数据成功，特征值：%@", characteristic.UUID);
        [self.connectedPeripheral readValueForCharacteristic:self.readCharacteristic];
    }
}

- (void)peripheral:(CBPeripheral *)peripheral
 didUpdateValueForCharacteristic:(CBCharacteristic *)characteristic
             error:(NSError *)error
{

    if (error) {
            WPLog(@"❌ 接收外设数据失败：%@", error.localizedDescription);
            return;
        }

    if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:UUID_NETWORK_READ_CHAR]]) {
        NSData *receivedData = characteristic.value;
        if (!receivedData || receivedData.length == 0) {
            WPLog(@"⚠️ 接收到空数据");
            return;
        }

        NSString *hexStr = [WPParseDataUtil transDataToHexString:receivedData];
        WPLog(@"✅ 接收到外设原始数据：");
        WPLog(@"   16进制：%@", hexStr);

        NSData *validJsonData = [self extractValidJsonDataFromRawData:receivedData];
        if (!validJsonData) {
            WPLog(@"❌ 提取有效JSON数据失败");
            return;
        }

        NSString *jsonStr = [[NSString alloc] initWithData:validJsonData encoding:NSUTF8StringEncoding];
        WPLog(@"✅ 提取的有效JSON字符串：%@", jsonStr ?: @"无法解析为UTF8");

        NSDictionary *responseDict = [self parseJsonDataToDict:validJsonData];
        if (responseDict) {
            WPLog(@"🎉 JSON解析成功：%@", responseDict);
            [self handlePeripheralResponse:responseDict];
        }
    }
}

#pragma mark - 私有方法
///蓝牙连接提示
- (void)showBluetoothSettingTip
{
    UIWindow *keyWindow = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            if (windowScene.windows.count > 0) {
                keyWindow = windowScene.windows.firstObject;
                break;
            }
        }
    }
    [UIAlertController wp_alertAviewWithTarget:keyWindow.rootViewController andAlertTitle:@"Bluetooth Connection Tips" andMessage:@"Bluetooth Not Open" andDefaultActionTitle:@"Setting" dHandler:^(UIAlertAction * _Nonnull action) {
        [self openBluetoothSetting];
    } andCancelActionTitle:@"Cancel" cHandler:^(UIAlertAction * _Nonnull action) {

    } completion:^{

    }];
}
///打开系统App设置
- (void)openBluetoothSetting
{
    NSURL *settingURL = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
    if ([[UIApplication sharedApplication] canOpenURL:settingURL]) {
        [[UIApplication sharedApplication] openURL:settingURL options:@{} completionHandler:^(BOOL success) {
            if (success) {
                WPLog(@"✅ 成功跳转到设置页面");
            } else {
                WPLog(@"❌ 跳转到设置页面失败");
            }
        }];
    }
}

///解析扫描到的蓝牙设备advertisementData 里面的信息
+ (NSDictionary<CBUUID *, NSData *> *)parseServiceDataFromAdvertisementData:(NSDictionary<NSString *, id> *)advertisementData
{
    if (!advertisementData) {
        return @{};
    }

    id serviceData = advertisementData[CBAdvertisementDataServiceDataKey];
    if (!serviceData || ![serviceData isKindOfClass:[NSDictionary class]]) {
        return @{};
    }

    return (NSDictionary<CBUUID *, NSData *> *)serviceData;
}

+ (NSData * _Nullable)serviceDataForUUID:(CBUUID *)serviceUUID
                      fromAdvertisementData:(NSDictionary<NSString *, id> *)advertisementData
{
    if (!serviceUUID || !advertisementData) {
        return nil;
    }

    NSDictionary<CBUUID *, NSData *> *serviceDataDict = [self parseServiceDataFromAdvertisementData:advertisementData];
    return serviceDataDict[serviceUUID];
}
/**
 将MAC特征码格式化为标准MAC地址（如10000054 → 10:00:00:54）
 @param macCode 原始特征码
 @return 标准格式MAC地址
 */
- (NSString *)formatMacCodeToStandard:(NSString *)macCode
{
    if (!macCode || macCode.length < 2) {
        return macCode;
    }
    
    NSMutableString *standardMac = [NSMutableString string];
    // 每2个字符加一个冒号
    for (NSInteger i = 0; i < macCode.length; i += 2) {
        NSRange range = NSMakeRange(i, MIN(2, macCode.length - i));
        [standardMac appendString:[macCode substringWithRange:range]];
        if (i + 2 < macCode.length) {
            [standardMac appendString:@":"];
        }
    }
    return standardMac;
}

/// 发送握手数据
- (void)sendHandshakeData
{
    if (!self.writeCharacteristic) {
        WPLog(@"❌ 写入特征值未初始化，无法发送数据");
        return;
    }

    WPCryptoKeyPair *keyPair = [WPCryptoUtil generateKeyPair];
    if (!keyPair) {
        WPLog(@"❌ 生成密钥对失败");
        return;
    }

    WPLog(@"✅ 私钥（Base64）：%@", [keyPair.privateKey base64EncodedStringWithOptions:0]);
    WPLog(@"✅ 公钥（Base64）：%@", [keyPair.publicKey base64EncodedStringWithOptions:0]);

    NSString *pubKeyBase64Str = [keyPair.publicKey base64EncodedStringWithOptions:0];
    NSDictionary *params = @{
        @"method": @"request_connection",
        @"value": pubKeyBase64Str,
        @"pcode": @"359762",
        @"length": @(pubKeyBase64Str.length)
    };

    NSJSONWritingOptions options = NSJSONWritingWithoutEscapingSlashes;
    NSError *error = nil;
    NSData *paramsData = [NSJSONSerialization dataWithJSONObject:params
                                                           options:options
                                                             error:&error];
    if (error) {
        WPLog(@"❌ 构造握手数据失败：%@", error.localizedDescription);
        return;
    }

    NSData *networkPduData = [WPParseDataUtil packNetworkPduWithJson:[[NSString alloc] initWithData:paramsData encoding:NSUTF8StringEncoding]
                                                              opcode:0x84
                                                     identification:0x01];

    [self writeData:networkPduData toCharacteristic:self.writeCharacteristic];
    WPLog(@"✅ 握手数据已发送，长度：%lu字节", (unsigned long)networkPduData.length);
}

/// 发送设置wifi数据
- (void)sendSetWiFiDataWithSSID:(NSString*)ssid pwd:(NSString*)pwd did:(NSString*)did uid:(NSString*)uid
{
    if (!self.writeCharacteristic) {
        WPLog(@"❌ 写入特征值未初始化，无法发送数据");
        return;
    }
    
    WPCryptoKeyPair *keyPair = [WPCryptoUtil generateKeyPair];
    if (!keyPair) {
        WPLog(@"❌ 生成密钥对失败");
        return;
    }
    
    NSData *shareKey = [WPCryptoUtil computeSharedSecretWithPrivateKey:keyPair.privateKey publicKey:keyPair.publicKey];
    WPLog(@"✅ shareKey--%@", shareKey);
    NSDictionary *valueParams = @{
        @"ssid": ssid,
        @"passwd": pwd,
        @"uid":uid,
        @"region": @"cn",
        @"domain":@"ssl://122.51.43.50:8883",
        @"key": @"Pool2025001",
        @"model": @"jk.POOL.G2635",
        @"timestamp": @([[NSDate date] timeIntervalSince1970] * 1000)
    };
    NSJSONWritingOptions options = NSJSONWritingWithoutEscapingSlashes;
    NSError *error = nil;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:valueParams
                                                       options:options
                                                         error:&error];
    
    NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
    
    NSString *valueDataStr = [WPAESUtil encryptString:jsonString withKey:shareKey withIV:[WPAESUtil generateIVWithDeviceId:did ivs:@"1111111111111111"]];

    NSDictionary *params = @{
        @"method": @"config_router",
        @"value": valueDataStr,
        @"length": @(valueDataStr.length)
    };

    NSData *paramsData = [NSJSONSerialization dataWithJSONObject:params
                                                           options:options
                                                             error:&error];
    if (error) {
        WPLog(@"❌ 构造配网数据失败：%@", error.localizedDescription);
        return;
    }

    NSData *networkPduData = [WPParseDataUtil packNetworkPduWithJson:[[NSString alloc] initWithData:paramsData encoding:NSUTF8StringEncoding]
                                                              opcode:0x84
                                                     identification:0x01];

    [self writeData:networkPduData toCharacteristic:self.writeCharacteristic];
    WPLog(@"✅ 配网数据已发送，长度：%lu字节", (unsigned long)networkPduData.length);
}


/// 发送心跳数据
- (void)sendHeartData
{
    if (!self.writeCharacteristic) {
        WPLog(@"❌ 写入特征值未初始化，无法发送数据");
        return;
    }

    WPCryptoKeyPair *keyPair = [WPCryptoUtil generateKeyPair];
    if (!keyPair) {
        WPLog(@"❌ 生成密钥对失败");
        return;
    }

    WPLog(@"✅ 私钥（Base64）：%@", [keyPair.privateKey base64EncodedStringWithOptions:0]);
    WPLog(@"✅ 公钥（Base64）：%@", [keyPair.publicKey base64EncodedStringWithOptions:0]);

    NSString *pubKeyBase64Str = [keyPair.publicKey base64EncodedStringWithOptions:0];
    NSDictionary *params = @{
        @"method": @"request_connection",
        @"value": pubKeyBase64Str,
        @"pcode": @"359762",
        @"length": @(pubKeyBase64Str.length)
    };

    NSJSONWritingOptions options = NSJSONWritingWithoutEscapingSlashes;
    NSError *error = nil;
    NSData *paramsData = [NSJSONSerialization dataWithJSONObject:params
                                                           options:options
                                                             error:&error];
    if (error) {
        WPLog(@"❌ 构造握手数据失败：%@", error.localizedDescription);
        return;
    }

    NSData *networkPduData = [WPParseDataUtil packNetworkPduWithJson:[[NSString alloc] initWithData:paramsData encoding:NSUTF8StringEncoding]
                                                              opcode:0x84
                                                     identification:0x01];

    [self writeData:networkPduData toCharacteristic:self.writeCharacteristic];
    WPLog(@"✅ 握手数据已发送，长度：%lu字节", (unsigned long)networkPduData.length);
}


///处理外设返回的数据
- (void)handlePeripheralResponse:(NSDictionary *)responseDict
{
    NSString *method = responseDict[@"method"];
    NSString *code = responseDict[@"code"];
    NSString *did =responseDict[@"did"];
    NSString *value = responseDict[@"value"];

    WPLog(@"📌 业务数据解析结果：");
    WPLog(@"   方法：%@", method ?: @"无");
    WPLog(@"   状态码：%@", code ?: @"无");
    WPLog(@"   设备id：%@", did ?: @"无");
    WPLog(@"   数据值：%@", value ?: @"无");

    if ([method isEqualToString:@"response_connection"]) {
        BOOL isSuccess = NO;
        if ([code isEqualToString:@"0"]) {
            WPLog(@"✅ 握手成功！外设did：%@", did);
            isSuccess = YES;
        } else {
            WPLog(@"❌ 握手失败，错误码：%@", code);
            isSuccess = NO;
        }
        
        if ([self.delegate respondsToSelector:@selector(wpBluetoothUtilDelegateWithSendHandDataSuccess:did:)]) {
            [self.delegate wpBluetoothUtilDelegateWithSendHandDataSuccess:isSuccess did:did];
        }
    }else if([method isEqualToString:@"response_router"]) {
        BOOL isSuccess = NO;
        if ([code isEqual:@(0)]) {
            WPLog(@"✅ 配网成功！");
            isSuccess = YES;
        } else {
            WPLog(@"❌ 配网失败，错误码：%@", code);
            isSuccess = NO;
        }
        if ([self.delegate respondsToSelector:@selector(wpBluetoothUtilDelegateWithSendSetWifiDataSuccess:)]) {
            [self.delegate wpBluetoothUtilDelegateWithSendSetWifiDataSuccess:isSuccess];
        }
    }
}

- (NSData * _Nullable)extractValidJsonDataFromRawData:(NSData *)rawData
{
    if (!rawData || rawData.length < 4) {
        WPLog(@"❌ 原始数据为空或长度不足");
        return nil;
    }

    NSString *hexStr = [WPParseDataUtil transDataToHexString:rawData];
    WPLog(@"🔍 原始16进制数据：%@", hexStr);

    NSString *startFlag = @"c0";
    NSString *endFlag = @"b2c0";
    NSString *jsonStartMark = @"7b";
    NSString *jsonEndMark = @"7d";

    NSRange jsonStartRange = [hexStr rangeOfString:jsonStartMark];
    if (jsonStartRange.location == NSNotFound) {
        WPLog(@"❌ 未找到JSON起始符 { ");
        return nil;
    }

    NSRange jsonEndRange = [hexStr rangeOfString:jsonEndMark options:NSBackwardsSearch];
    if (jsonEndRange.location == NSNotFound) {
        WPLog(@"❌ 未找到JSON结束符 } ");
        return nil;
    }

    NSInteger jsonStartIndex = jsonStartRange.location;
    NSInteger jsonEndIndex = jsonEndRange.location + jsonEndRange.length;
    NSString *jsonHexStr = [hexStr substringWithRange:NSMakeRange(jsonStartIndex, jsonEndIndex - jsonStartIndex)];
    WPLog(@"🔍 提取的JSON16进制：%@", jsonHexStr);

    NSData *jsonData = [self dataFromHexString:jsonHexStr];
    if (!jsonData) {
        WPLog(@"❌ 16进制转Data失败");
        return nil;
    }

    return jsonData;
}

- (NSData * _Nullable)dataFromHexString:(NSString *)hexString
{
    if (!hexString || hexString.length % 2 != 0) {
        WPLog(@"❌ 16进制字符串为空或长度为奇数");
        return nil;
    }

    NSMutableData *data = [NSMutableData data];
    for (NSUInteger i = 0; i < hexString.length; i += 2) {
        NSString *subStr = [hexString substringWithRange:NSMakeRange(i, 2)];
        NSScanner *scanner = [NSScanner scannerWithString:subStr];
        unsigned int hexVal;
        if ([scanner scanHexInt:&hexVal]) {
            [data appendBytes:&hexVal length:1];
        } else {
            WPLog(@"❌ 16进制字符解析失败：%@", subStr);
            return nil;
        }
    }
    return data;
}

- (NSDictionary * _Nullable)parseJsonDataToDict:(NSData *)jsonData
{
    if (!jsonData) return nil;

    NSError *error = nil;
    NSDictionary *dict = [NSJSONSerialization JSONObjectWithData:jsonData
                                                         options:NSJSONReadingMutableContainers
                                                           error:&error];
    if (error) {
        WPLog(@"❌ JSON解析失败：%@", error.localizedDescription);
        NSString *rawStr = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
        WPLog(@"⚠️ 原始JSON字符串：%@", rawStr ?: @"无法转字符串");
        return nil;
    }

    return dict;
}

- (NSString *)hexStringFromData:(NSData *)data
{
    if (!data) {
        return @"(null)";
    }

    NSMutableString *hexString = [NSMutableString stringWithCapacity:data.length * 2];
    const unsigned char *bytes = data.bytes;

    for (NSUInteger i = 0; i < data.length; i++) {
        [hexString appendFormat:@"%02X ", bytes[i]];
    }

    return [hexString stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
}

@end
