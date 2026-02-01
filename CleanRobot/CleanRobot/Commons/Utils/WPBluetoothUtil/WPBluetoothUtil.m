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


#define UUID_COMMUNICATION_SERVICE  @"00000004-164C-4b74-bd43-4372ea5dba32"
#define UUID_NETWORK_SERVICE        @"0000fd32-0000-1000-8000-00805f9b34fb"
#define UUID_NETWORK_READ_CHAR      @"00002a02-0000-1000-8000-00805f9b34fb"
#define UUID_NETWORK_WRITE_CHAR     @"00002a03-0000-1000-8000-00805f9b34fb"

@interface WPBluetoothUtil ()<CBCentralManagerDelegate, CBPeripheralDelegate>
{
//    NSTimer *_timer;
    CBManagerState _managerState; //当前蓝牙连接状态
    BOOL _isScanning;
}
@property (nonatomic, strong) CBCentralManager *centralManager; //中心管理器
@property (nonatomic, strong) CBPeripheral *connectedPeripheral; //外围设备
@property (nonatomic, strong) CBCharacteristic *writeCharacteristic;  // 写入特征值（仅发数据）
@property (nonatomic, strong) CBCharacteristic *readCharacteristic; // 读取/通知特征值（收数据）

@end

@implementation WPBluetoothUtil

#pragma mark - 单例实现
+ (instancetype)sharedUtil
{
    static WPBluetoothUtil *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
        // 初始化蓝牙中心管理者
        sharedInstance.centralManager = [[CBCentralManager alloc] initWithDelegate:sharedInstance
                                                                              queue:dispatch_get_main_queue()
                                                                            options:@{CBCentralManagerOptionShowPowerAlertKey: @YES}];
        sharedInstance->_isScanning = NO;
    });
    return sharedInstance;
}

// 禁止手动初始化
- (instancetype)init
{
    static BOOL initialized = NO;
    NSAssert(!initialized, @"请使用+sharedUtil获取单例实例，禁止手动init");
    if (self = [super init]) {
        initialized = YES;
    }
    return self;
}

#pragma mark - 权限管理
///检查当前蓝牙情况  type  1：表示握手、配网模式  2：表示普通模式
- (void)checkBluetoothWithType:(NSInteger)type
{
    if (_managerState != CBManagerStatePoweredOn) {
        [self showBluetoothSettingTip];
    }else{
        [self startScanWithType:type];
    }
}

///蓝牙没开启，没权限的弹窗提示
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

///跳转到蓝牙设置页面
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


#pragma mark - 设备扫描/重新扫描设备
///type  1：表示握手、配网模式  2：表示普通模式
- (void)startScanWithType:(NSInteger)type
{
    self.connectedPeripheral = nil;
    self.writeCharacteristic = nil;
    self.readCharacteristic = nil;
    [self.centralManager scanForPeripheralsWithServices:@[[CBUUID UUIDWithString:UUID_NETWORK_SERVICE]] options:nil];
}
//停止扫描
- (void)stopScan
{
    if (self->_isScanning) {
        [self.centralManager stopScan];
        self->_isScanning = NO;
        WPLog(@"蓝牙扫描已停止");
    }
}

#pragma mark - 状态监听
#pragma mark - CBCentralManagerDelegate
// 中心管理器状态更新回调
- (void)centralManagerDidUpdateState:(CBCentralManager *)central
{
    _managerState = central.state;
    switch (central.state) {
        case CBManagerStatePoweredOn:
            WPLog(@"蓝牙已开启，开始扫描设备");
            
            break;
        case CBManagerStatePoweredOff: // 蓝牙未开启（核心状态）
            WPLog(@"蓝牙未开启");
            [self showBluetoothSettingTip]; // 调用弹窗+跳转设置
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

// 扫描到外设
- (void)centralManager:(CBCentralManager *)central
 didDiscoverPeripheral:(CBPeripheral *)peripheral
     advertisementData:(NSDictionary<NSString *, id> *)advertisementData
                  RSSI:(NSNumber *)RSSI
{
    
    WPLog(@"发现设备：%@ - RSSI: %@ - advertisementData: %@", peripheral.name, RSSI, advertisementData);
    
    NSDictionary<CBUUID *, NSData *> *serviceData = [WPBluetoothUtil parseServiceDataFromAdvertisementData:advertisementData];
    if (serviceData.count > 0) {
        NSString *serveDataStr = @"";
        for (CBUUID *uuid in serviceData) {
            NSData *data = serviceData[uuid];
            WPLog(@"UUID: %@, Data: %@", uuid, [self hexStringFromData:data]);
            serveDataStr = [[NSString alloc] initWithData:data encoding:NSASCIIStringEncoding];
            WPLog(@"serveDataStr-----%@", serveDataStr);
        }
        if (WPStrIsNotEmpty(serveDataStr)) {
            // 过滤设备
            if ([serveDataStr containsString:@"blk"]) {
                self.connectedPeripheral = peripheral;
                self.connectedPeripheral.delegate = self;
                [self.centralManager stopScan];
                [self.centralManager connectPeripheral:peripheral options:nil];
            }
        }
    }
    
    
}

// 成功连接设备
- (void)centralManager:(CBCentralManager *)central didConnectPeripheral:(CBPeripheral *)peripheral
{
    WPLog(@"已连接设备：%@", peripheral.name);
    [peripheral discoverServices: @[[CBUUID UUIDWithString:UUID_NETWORK_SERVICE]]]; // 发现所有服务
}

// 发现服务后
- (void)peripheral:(CBPeripheral *)peripheral didDiscoverServices:(NSError *)error
{
    for (CBService *service in peripheral.services) {
        WPLog(@"发现服务：%@", service.UUID);
        if ([service.UUID isEqual:[CBUUID UUIDWithString:UUID_NETWORK_SERVICE]]) {
            // 精准发现读写两个特征值（避免发现无关特征值）
            NSArray *targetChars = @[
                [CBUUID UUIDWithString:UUID_NETWORK_READ_CHAR],
                [CBUUID UUIDWithString:UUID_NETWORK_WRITE_CHAR]
            ];
            [peripheral discoverCharacteristics:targetChars forService:service];
            break;
        }
    }
}

// 发现特征后
- (void)peripheral:(CBPeripheral *)peripheral
didDiscoverCharacteristicsForService:(CBService *)service
             error:(NSError *)error
{
    
    for (CBCharacteristic *characteristic in service.characteristics) {
        WPLog(@"发现特征：%@", characteristic.UUID);
        
        if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:UUID_NETWORK_WRITE_CHAR]]) {
            self.writeCharacteristic = characteristic;
            // 订阅通知
//            if (characteristic.properties & CBCharacteristicPropertyNotify) {
//                [peripheral setNotifyValue:YES forCharacteristic:characteristic];
//            }
//            // 读取初始值
//            if (characteristic.properties & CBCharacteristicPropertyRead) {
//                [peripheral readValueForCharacteristic:characteristic];
//            }
            
            [self sendHandshakeData];
//            _timer = [NSTimer scheduledTimerWithTimeInterval:1.0
//                                                              target:self
//                                                            selector:@selector(timerFire)
//                                                            userInfo:nil
//                                                             repeats:YES];
        //匹配读取/通知特征值
        }else if([characteristic.UUID isEqual:[CBUUID UUIDWithString:UUID_NETWORK_READ_CHAR]]) {
            self.readCharacteristic = characteristic;
        }
    }
}


- (void)timerFire
{
    [self.connectedPeripheral readValueForCharacteristic:self.readCharacteristic];
}

// 写入数据结果回调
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


// 接收到外设返回的数据
- (void)peripheral:(CBPeripheral *)peripheral
 didUpdateValueForCharacteristic:(CBCharacteristic *)characteristic
             error:(NSError *)error
{
    
    if (error) {
            WPLog(@"❌ 接收外设数据失败：%@", error.localizedDescription);
            return;
        }
        
    // 仅处理读取/通知特征值的数据
    if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:UUID_NETWORK_READ_CHAR]]) {
        NSData *receivedData = characteristic.value;
        if (!receivedData || receivedData.length == 0) {
            WPLog(@"⚠️ 接收到空数据");
            return;
        }
        
        // 1. 打印原始数据（保留调试）
        NSString *hexStr = [WPParseDataUtil transDataToHexString:receivedData];
        WPLog(@"✅ 接收到外设原始数据：");
        WPLog(@"   16进制：%@", hexStr);
        
        // 2. 剥离协议头/尾，提取有效JSON数据
        NSData *validJsonData = [self extractValidJsonDataFromRawData:receivedData];
        if (!validJsonData) {
            WPLog(@"❌ 提取有效JSON数据失败");
            return;
        }
        
        // 3. 转UTF8字符串（有效JSON部分）
        NSString *jsonStr = [[NSString alloc] initWithData:validJsonData encoding:NSUTF8StringEncoding];
        WPLog(@"✅ 提取的有效JSON字符串：%@", jsonStr ?: @"无法解析为UTF8");
        
        // 4. JSON字符串转字典（业务层可用）
        NSDictionary *responseDict = [self parseJsonDataToDict:validJsonData];
        if (responseDict) {
            WPLog(@"🎉 JSON解析成功：%@", responseDict);
            // 解析成功后处理业务逻辑
            [self handlePeripheralResponse:responseDict];
        }
    }
}


#pragma Privacy Method
// 发送握手数据
- (void)sendHandshakeData
{
    if (!self.writeCharacteristic) {
        WPLog(@"❌ 写入特征值未初始化，无法发送数据");
        return;
    }
    
    // 生成密钥对
    WPCryptoKeyPair *keyPair = [WPCryptoUtil generateKeyPair];
    if (!keyPair) {
        WPLog(@"❌ 生成密钥对失败");
        return;
    }
    
    WPLog(@"✅ 私钥（Base64）：%@", [keyPair.privateKey base64EncodedStringWithOptions:0]);
    WPLog(@"✅ 公钥（Base64）：%@", [keyPair.publicKey base64EncodedStringWithOptions:0]);
    
    // 构造握手参数字典
    NSString *pubKeyBase64Str = [keyPair.publicKey base64EncodedStringWithOptions:0];
    NSDictionary *params = @{
        @"method": @"request_connection",
        @"value": pubKeyBase64Str,
        @"pcode": @"359762",
        @"length": @(pubKeyBase64Str.length)
    };
    
    // 字典转JSON Data
    NSJSONWritingOptions options = NSJSONWritingWithoutEscapingSlashes;
    NSError *error = nil;
    NSData *paramsData = [NSJSONSerialization dataWithJSONObject:params
                                                           options:options
                                                             error:&error];
    if (error) {
        WPLog(@"❌ 构造握手数据失败：%@", error.localizedDescription);
        return;
    }
    
    // 打包数据（按硬件协议）
    NSData *networkPduData = [WPParseDataUtil packNetworkPduWithJson:[[NSString alloc] initWithData:paramsData encoding:NSUTF8StringEncoding]
                                                              opcode:0x84
                                                     identification:0x01];
    
    // 写入数据到外设
    [self writeData:networkPduData toCharacteristic:self.writeCharacteristic];
    WPLog(@"✅ 握手数据已发送，长度：%lu字节", (unsigned long)networkPduData.length);
}

/// 处理外设返回的业务数据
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
    
    // 根据method处理不同响应
    if ([method isEqualToString:@"response_connection"]) {
        if ([code isEqualToString:@"0"]) {
            WPLog(@"✅ 握手成功！外设返回值：%@", value);
            // 握手成功后的逻辑（如保存did、开始通信）
        } else {
            WPLog(@"❌ 握手失败，错误码：%@", code);
        }
    }
}


/// 剥离蓝牙协议头/尾，提取有效JSON数据
- (NSData * _Nullable)extractValidJsonDataFromRawData:(NSData *)rawData
{
    if (!rawData || rawData.length < 4) {
        WPLog(@"❌ 原始数据为空或长度不足");
        return nil;
    }
    
    // 1. 转16进制字符串（便于查找分隔符）
    NSString *hexStr = [WPParseDataUtil transDataToHexString:rawData];
    WPLog(@"🔍 原始16进制数据：%@", hexStr);
    
    // 2. 定义协议分隔符（根据硬件实际协议调整，这里从你的数据中提取）
    NSString *startFlag = @"c0";       // 起始符
    NSString *endFlag = @"b2c0";       // 结束符
    NSString *jsonStartMark = @"7b";   // JSON起始符 { 的16进制
    NSString *jsonEndMark = @"7d";     // JSON结束符 } 的16进制
    
    // 3. 查找JSON起始位置（找到第一个 { ）
    NSRange jsonStartRange = [hexStr rangeOfString:jsonStartMark];
    if (jsonStartRange.location == NSNotFound) {
        WPLog(@"❌ 未找到JSON起始符 { ");
        return nil;
    }
    
    // 4. 查找JSON结束位置（找到最后一个 } ）
    NSRange jsonEndRange = [hexStr rangeOfString:jsonEndMark options:NSBackwardsSearch];
    if (jsonEndRange.location == NSNotFound) {
        WPLog(@"❌ 未找到JSON结束符 } ");
        return nil;
    }
    
    // 5. 截取JSON部分的16进制字符串
    NSInteger jsonStartIndex = jsonStartRange.location;
    NSInteger jsonEndIndex = jsonEndRange.location + jsonEndRange.length;
    NSString *jsonHexStr = [hexStr substringWithRange:NSMakeRange(jsonStartIndex, jsonEndIndex - jsonStartIndex)];
    WPLog(@"🔍 提取的JSON16进制：%@", jsonHexStr);
    
    // 6. 16进制字符串转NSData
    NSData *jsonData = [self dataFromHexString:jsonHexStr];
    if (!jsonData) {
        WPLog(@"❌ 16进制转Data失败");
        return nil;
    }
    
    return jsonData;
}

/**
 16进制字符串转NSData（核心工具方法）
 @param hexString 16进制字符串（如"7b22636f6465223a2230227d"）
 @return NSData（失败返回nil）
 */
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

/**
 解析外设返回的JSON数据为字典
 @param jsonData 有效JSON数据
 @return 解析后的字典（失败返回nil）
 */
- (NSDictionary * _Nullable)parseJsonDataToDict:(NSData *)jsonData {
    if (!jsonData) return nil;
    
    NSError *error = nil;
    NSDictionary *dict = [NSJSONSerialization JSONObjectWithData:jsonData
                                                         options:NSJSONReadingMutableContainers
                                                           error:&error];
    if (error) {
        WPLog(@"❌ JSON解析失败：%@", error.localizedDescription);
        // 打印原始字符串辅助调试
        NSString *rawStr = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
        WPLog(@"⚠️ 原始JSON字符串：%@", rawStr ?: @"无法转字符串");
        return nil;
    }
    
    return dict;
}



// 向设备写入数据
- (void)writeData:(NSData *)data toCharacteristic:(CBCharacteristic *)characteristic
{
    [self.connectedPeripheral writeValue:data
                        forCharacteristic:characteristic
                                     type:CBCharacteristicWriteWithResponse];
}


#pragma mark - Public Methods - 广播数据解析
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
