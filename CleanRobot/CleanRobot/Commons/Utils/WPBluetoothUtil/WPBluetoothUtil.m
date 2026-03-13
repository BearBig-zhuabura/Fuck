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
    WPBluetoothConnectService _service; //当前服务
    WPMethod _method; //当前主动发送的指令的method
    NSString *_deviceSN; //已绑定设备的SN 普通模式 做匹配作用
    NSTimer *_heartbeatTimer; //心跳定时器
    WPSendDataToDeviceCallBack _resCallBack; //发送指令给设备时的回调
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
#pragma 检测蓝牙状态
///deviceSN  当为普通模式时 使用设备的sn比对连接设备
- (void)checkBluetoothWithService:(WPBluetoothConnectService)service deviceSN:(NSString *)deviceSN
{
    _service = service;
    if (service == WPCOMMUNICATION_SERVICE) {
        _deviceSN = deviceSN;
    }
    self.deviceArr = [NSMutableArray array];
    [self stopHeartbeatTimer];
    if (_managerState == CBManagerStatePoweredOn) {
        [self startScanWithService:service];
    }
}

#pragma 开始扫描设备
- (void)startScanWithService:(NSInteger)service
{
    self.connectedPeripheral = nil;
    self.writeCharacteristic = nil;
    self.readCharacteristic = nil;
    self->_isScanning = YES;
    [self.deviceArr removeAllObjects];
    if (service == WPNETWORK_SERVICE) {
        WPLog(@"扫描设备-配网模式");
        [self.centralManager scanForPeripheralsWithServices:@[[CBUUID UUIDWithString:UUID_NETWORK_SERVICE]] options:nil];
    }else{
        WPLog(@"扫描设备-普通模式");
        [self.centralManager scanForPeripheralsWithServices:nil options:nil];
    }
    
}

#pragma 停止扫描
- (void)stopScan
{
    [self.centralManager stopScan];
    self->_isScanning = NO;
    WPLog(@"蓝牙扫描已停止");
}
#pragma 断开连接
- (void)disConnnect
{
    if (self.connectedPeripheral) {
        [self.centralManager cancelPeripheralConnection:self.connectedPeripheral];
        self.connectedPeripheral = nil;
        self.writeCharacteristic = nil;
        self.readCharacteristic = nil;
        [self stopHeartbeatTimer];
    }
}

#pragma 握手时连接设备
- (void)connectDeviceWithPeripheral:(CBPeripheral *)peripheral
{
    [self stopScan];
    self.connectedPeripheral = peripheral;
    self.connectedPeripheral.delegate = self;
    [self.centralManager connectPeripheral:peripheral options:nil];
}

#pragma 配网时连接设备
- (void)setDeviceWifiWithPeripheral:(CBPeripheral *)peripheral did:(NSString*)did wifiSSId:(NSString*)wifiSSId wifiPwd:(NSString*)wifiPwd uid:(NSString*)uid
{
    [self stopScan];
    self.connectedPeripheral = peripheral;
    self.connectedPeripheral.delegate = self;
    [self sendSetWiFiDataWithSSID:wifiSSId pwd:wifiPwd did: did uid: uid];
}

#pragma 断开连接
- (void)stopConnectDeviceWithRes:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodStopConnect;
    _resCallBack = result;
    [self sendToDeviceData:@{@"disconnect": @{},@"id": [NSDate current13BitTimeStamp]} methods:@"stop_connect"];
}

#pragma 设备开始清洁
- (void)deviceStartCleaningWithData:(NSDictionary *)data res:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodStartCleaning;
    _resCallBack = result;
    [self sendToDeviceData:data methods:@"start_cleaning"];
}

#pragma 设备停止清洁
- (void)deviceStopCleaningWithRes:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodStopCleaning;
    _resCallBack = result;
    [self sendToDeviceData:@{@"clean_stop": @{},@"id": [NSDate current13BitTimeStamp]} methods:@"stop_cleaning"];
}

#pragma 设备清洁模式切换
- (void)deviceSwitchModeWithData:(NSDictionary *)data res:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodSwitchMode;
    _resCallBack = result;
    [self sendToDeviceData:data methods:@"switch_mode"];
}

#pragma 获取设备清洁偏好
- (void)getDeviceCleanPreWithRes:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodGetCleanPre;
    _resCallBack = result;
    [self sendToDeviceData:@{@"get_clean_pre": @{},@"id": [NSDate current13BitTimeStamp]} methods:@"get_clean_pre"];
}

#pragma 获取/设置设备出水挂岸参数
- (void)getDeviceCleanParamsWithRes:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodGetCleanParams;
    _resCallBack = result;
    [self sendToDeviceData:@{@"clean_params": @{},@"id": [NSDate current13BitTimeStamp]} methods:@"get_clean_params"];
}
- (void)setDeviceCleanParamsWithData:(NSDictionary*)data res:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodSetCleanParams;
    _resCallBack = result;
    [self sendToDeviceData:data methods:@"set_clean_params"];
}

#pragma 获取设备清洁日志
- (void)getDeviceCleanLogWithRes:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodSetCleanLog;
    _resCallBack = result;
    [self sendToDeviceData:@{@"get_clean_log": @{},@"id": [NSDate current13BitTimeStamp]} methods:@"get_clean_log"];
}

#pragma 获取设备信息
- (void)getDeviceDEVWithRes:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodGetDev;
    _resCallBack = result;
    [self sendToDeviceData:@{@"DEV": @{},@"id": [NSDate current13BitTimeStamp]} methods:@"dev"];
}

#pragma 地图相关
- (void)getMapWithRes:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodGetMap;
    _resCallBack = result;
    [self sendToDeviceData:@{@"get_map": @{},@"id": [NSDate current13BitTimeStamp]} methods:@"get_map"];
}
- (void)getMapListWithRes:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodGetMapList;
    _resCallBack = result;
    [self sendToDeviceData:@{@"get_map": @{@"list_maps":@(true)},@"id": [NSDate current13BitTimeStamp]} methods:@"get_map_list"];
}
- (void)switchMapWithData:(NSDictionary*)data res:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodGetMapSwitchMap;
    _resCallBack = result;
    [self sendToDeviceData:data methods:@"switch_map"];
}
- (void)deleteMapWithData:(NSDictionary *)data res:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodGetMapDeleteMap;
    _resCallBack = result;
    [self sendToDeviceData:data methods:@"delete_map"];
}

#pragma OTA升级
- (void)otaUpgradeWithData:(NSDictionary*)data res:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodOTAUpgrade;
    _resCallBack = result;
    [self sendToDeviceData:data methods:@"ota_upgrade"];
}

#pragma 耗材滚刷耐久及更换时间获取
- (void)getRollerBrushWithRes:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodGetRollerBrush;
    _resCallBack = result;
    [self sendToDeviceData:@{@"get_roller_brush": @{},@"id": [NSDate current13BitTimeStamp]} methods:@"get_roller_brush"];
}

#pragma 耗材滚刷耐久及当前更换时间重置
- (void)setRollerBrushWithData:(NSDictionary*)data res:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodResetBrush;
    _resCallBack = result;
    [self sendToDeviceData:data methods:@"reset_brush"];
}

#pragma 超细滤网耐久及更换时间获取
- (void)getUltraFineFilterWithRes:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodGetUltraFineFilter;
    _resCallBack = result;
    [self sendToDeviceData:@{@"get_ultra_fine_filter": @{},@"id": [NSDate current13BitTimeStamp]} methods:@"get_ultra_fine_filter"];
}

#pragma 超细滤网耐久及当前更换时间重置
- (void)setUltraFineFilterWithData:(NSDictionary*)data res:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodResetFilter;
    _resCallBack = result;
    [self sendToDeviceData:data methods:@"reset_filter"];
}

#pragma 履带耐久及更换时间获取
- (void)getCaterpillarTreadWithRes:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodGetCaterpillarTread;
    _resCallBack = result;
    [self sendToDeviceData:@{@"get_caterpillar_tread": @{},@"id": [NSDate current13BitTimeStamp]} methods:@"get_caterpillar_tread"];
}

#pragma 履带耐久及当前更换时间重置
- (void)setCaterpillarTreadWithData:(NSDictionary*)data res:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodResetTread;
    _resCallBack = result;
    [self sendToDeviceData:data methods:@"reset_tread"];
}

#pragma 擦拭雷达次数重置
- (void)setScanWithRes:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodResetScan;
    _resCallBack = result;
    [self sendToDeviceData:@{@"reset_scan": @{},@"id": [NSDate current13BitTimeStamp]} methods:@"reset_scan"];
}

#pragma 擦拭摄像头次数重置
- (void)setCameraWithRes:(WPSendDataToDeviceCallBack)result
{
    _method = WPMethodResetCamera;
    _resCallBack = result;
    [self sendToDeviceData:@{@"reset_camera": @{},@"id": [NSDate current13BitTimeStamp]} methods:@"reset_camera"];
}


#pragma 写入数据给外设
- (void)writeData:(NSData *)data toCharacteristic:(CBCharacteristic *)characteristic
{
    [self.connectedPeripheral writeValue:data
                        forCharacteristic:characteristic
                                     type:CBCharacteristicWriteWithResponse];
}

#pragma mark - CBCentralManagerDelegate
#pragma 蓝牙状态
- (void)centralManagerDidUpdateState:(CBCentralManager *)central
{
    //记录一下当前中心管理器连接状态
    _managerState = central.state;
    NSString *firstAuth = WPGetUserDefaults(WP_FirstAuthBluetooth);
    BOOL isFirstAuthed = WPStrIsNotEmpty(firstAuth);
    BOOL isAuthed = [firstAuth isEqualToString:@"1"];
    switch (central.state) {
        case CBManagerStatePoweredOn:
            WPLog(@"蓝牙已开启，开始扫描设备");
            if (!isFirstAuthed || !isAuthed) {
                [self checkBluetoothWithService:_service deviceSN:_deviceSN];
                WPSetUserDefaults(@"1", WP_FirstAuthBluetooth);
            }
            break;
        case CBManagerStatePoweredOff:
            WPLog(@"蓝牙未开启");
            WPSetUserDefaults(@"0", WP_FirstAuthBluetooth);
            [self stopHeartbeatTimer];
            [self showBluetoothSettingTip];
            break;
        case CBManagerStateUnsupported:
            WPLog(@"设备不支持蓝牙");
            [MBProgressHUD showTips:@"Not Support Bluetooth"];
            break;
        case CBManagerStateUnauthorized:
            WPLog(@"蓝牙权限未授权");
            WPSetUserDefaults(@"0", WP_FirstAuthBluetooth);
            [self stopHeartbeatTimer];
            [self showBluetoothSettingTip];
            break;
        case CBManagerStateResetting:
            WPLog(@"蓝牙正在重置");
            break;
        case CBManagerStateUnknown:
            WPLog(@"蓝牙状态未知");
            WPSetUserDefaults(@"0", WP_FirstAuthBluetooth);
            break;
        default:
            WPLog(@"蓝牙不可用，状态：%ld", (long)central.state);
            break;
    }
    
    if ([self.delegate respondsToSelector:@selector(wpBluetoothUtilDelegateWithConnectState:)]) {
        [self.delegate wpBluetoothUtilDelegateWithConnectState:central.state];
    }
}


#pragma 发现设备
- (void)centralManager:(CBCentralManager *)central
 didDiscoverPeripheral:(CBPeripheral *)peripheral
     advertisementData:(NSDictionary<NSString *, id> *)advertisementData
                  RSSI:(NSNumber *)RSSI
{

    WPLog(@"发现设备：%@ - RSSI: %@ - advertisementData: %@", peripheral.name, RSSI, advertisementData);
    
    if (_service == WPCOMMUNICATION_SERVICE && advertisementData[@"kCBAdvDataLocalName"]!=nil) {
        if ([_deviceSN isEqualToString:advertisementData[@"kCBAdvDataLocalName"]]) {
            [self connectDeviceWithPeripheral:peripheral];
        }
    }else{
        NSDictionary<CBUUID *, NSData *> *advData = [WPBluetoothUtil parseServiceDataFromAdvertisementData:advertisementData];
        if (advData.count > 0) {
            for (CBUUID *uuid in advData) {
                NSData *data = advData[uuid];
                WPLog(@"UUID: %@, Data: %@", uuid, [WPParseDataUtil bytesToHex:data]);
                NSString *advDataStr = [[NSString alloc] initWithData:data encoding:NSASCIIStringEncoding];
                WPLog(@"advDataStr-----%@", advDataStr);
                if (WPStrIsNotEmpty(advDataStr)) {
                    if ([advDataStr containsString:@"blk"] && advertisementData[@"kCBAdvDataLocalName"]!=nil) {
                        NSArray *strArr = [advDataStr componentsSeparatedByString:@"-"];
                        
                        if (strArr.count > 2) {
                            //获取设备名称
                            NSString *deviceName = advertisementData[@"kCBAdvDataLocalName"] ?: @"";
                            //检查数组中是否已存在同名设备
                            BOOL isDeviceExisted = NO;
                            for (NSDictionary *existDevice in self.deviceArr) {
                                NSString *existDeviceName = existDevice[@"deviceName"] ?: @"";
                                if ([existDeviceName isEqualToString:deviceName]) {
                                    isDeviceExisted = YES;
                                    break;
                                }
                            }
                            //仅当设备不存在时才添加
                            if (!isDeviceExisted) {
                                NSString *macAddr = [self formatMacCodeToStandard:strArr.lastObject];
                                NSDictionary *device = @{
                                    @"deviceName": deviceName,
                                    @"deviceServiceName": advDataStr,
                                    @"macAddress": macAddr,
                                    @"peripheral": peripheral
                                };
                                [self.deviceArr addObject:device];
                            }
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

#pragma 已连接设备
- (void)centralManager:(CBCentralManager *)central didConnectPeripheral:(CBPeripheral *)peripheral
{
    WPLog(@"已连接设备：%@", peripheral.name);
    if ([self.delegate respondsToSelector:@selector(wpBluetoothUtilDelegateWithConnectDeviceSuccess:)]) {
        [self.delegate wpBluetoothUtilDelegateWithConnectDeviceSuccess:YES];
    }
    if (_service == WPNETWORK_SERVICE) {
        ///配网服务
        [peripheral discoverServices: @[[CBUUID UUIDWithString:UUID_NETWORK_SERVICE]]];
    }else{
        ///普通服务
        [peripheral discoverServices: @[[CBUUID UUIDWithString:UUID_COMMUNICATION_SERVICE]]];
    }
    
}

#pragma mark - CBPeripheralDelegate
#pragma 发现服务
- (void)peripheral:(CBPeripheral *)peripheral didDiscoverServices:(NSError *)error
{
    WPLog(@"发现服务：%@", peripheral.name);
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
            NSArray *targetChars = @[
                [CBUUID UUIDWithString:UUID_COMMUNICATION_READ_CHAR],
                [CBUUID UUIDWithString:UUID_COMMUNICATION_WRITE_CHAR]
            ];
            [peripheral discoverCharacteristics:targetChars forService:service];
            break;
        }
    }
}

#pragma 发现特征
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
            [self.connectedPeripheral setNotifyValue:YES forCharacteristic:characteristic];
            if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:UUID_COMMUNICATION_WRITE_CHAR]]) {
                self.writeCharacteristic = characteristic;
                [self startHeartbeatTimer];
            }else if([characteristic.UUID isEqual:[CBUUID UUIDWithString:UUID_COMMUNICATION_READ_CHAR]]) {
                self.readCharacteristic = characteristic;
            }
        }
    }
}

#pragma 写入数据回调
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

#pragma 接受数据回调
- (void)peripheral:(CBPeripheral *)peripheral
 didUpdateValueForCharacteristic:(CBCharacteristic *)characteristic
             error:(NSError *)error
{
    if (error) {
        WPLog(@"❌ 接收外设数据失败：%@", error.localizedDescription);
        return;
    }
    
    ///配网模式
    if ([characteristic.UUID isEqual:[CBUUID UUIDWithString:UUID_NETWORK_READ_CHAR]]) {
        NSData *receivedData = characteristic.value;
        if (!receivedData || receivedData.length == 0) {
            WPLog(@"⚠️ 接收到配网空数据");
            return;
        }

        NSString *hexStr = [WPParseDataUtil bytesToHex:receivedData];
        WPLog(@"✅ 接收到配网原始16进制字符串数据：%@", hexStr);

        NSData *validJsonData = [self extractValidJsonDataFromRawData:receivedData];
        if (!validJsonData) {
            WPLog(@"❌ 提取配网有效JSON数据失败");
            return;
        }
        ///转成字典
        NSError *jsonerror = nil;
        NSDictionary *networkRes = [NSJSONSerialization JSONObjectWithData:validJsonData
                                                             options:NSJSONReadingMutableContainers
                                                               error:&jsonerror];
        if (networkRes) {
            WPLog(@"✅ 配网JSON解析成功：%@", networkRes);
            [self handlePeripheralResponse:networkRes];
        }
    }
    ///普通模式
    else if([characteristic.UUID isEqual:[CBUUID UUIDWithString:UUID_COMMUNICATION_READ_CHAR]]){
        NSData *receivedData = characteristic.value;
        if (!receivedData || receivedData.length == 0) {
            WPLog(@"⚠️ 接收到普通模式空数据");
            return;
        }
        WPLog(@"✅ 接收到普通模式原始数据：%@", receivedData);
        if (receivedData.length == 22) {
            NSDictionary *infoRes = [WPParseDataUtil parseDeviceHeartDataWithInputData:receivedData];
            if (infoRes) {
                WPLog(@"✅ 收到蓝牙模式设备基本信息：%@", infoRes);
                if ([self.delegate respondsToSelector:@selector(wpBluetoothUtilDelegateWithGetDeviceBaseInfoRes:)]) {
                    [self.delegate wpBluetoothUtilDelegateWithGetDeviceBaseInfoRes:infoRes];
                }
            }
        }else{
            NSData *validJsonData = [self extractValidJsonDataFromRawData:receivedData];
            if (!validJsonData) {
                WPLog(@"❌ 提取主动发送指令的有效JSON数据失败");
                return;
            }
            ///转成字典
            NSError *jsonerror = nil;
            NSDictionary *modeRes = [NSJSONSerialization JSONObjectWithData:validJsonData
                                                                 options:NSJSONReadingMutableContainers
                                                                    error:&jsonerror];
            
            WPLog(@"✅ 提取主动发送指令的有效JSON：%@", modeRes);
            if (modeRes) {
                if ([modeRes[@"code"] isEqual:@(0)]) {
                    if (_resCallBack) {
                        _resCallBack(modeRes);
                        _resCallBack = nil;
                    }
                }else{
                    [MBProgressHUD showTips: [[WPLanguageUtil sharedManager]localizedStringForKey:@"requestFailed"]];
                }
            }else{
                [MBProgressHUD showTips: [[WPLanguageUtil sharedManager]localizedStringForKey:@"requestFailed"]];
            }
        }
    }
}


#pragma mark - 私有方法
///======================蓝牙连接设置开始========================
///蓝牙连接提示
- (void)showBluetoothSettingTip
{
    [WPAlertView alertWithTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"bluetoothPermissionNotAuthorized"] message:[[WPLanguageUtil sharedManager] localizedStringForKey:@"grantBluetoothPermission"] primaryButtonTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"setting"] secondaryButtonTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"cancel"]  primaryAction:^{
        [self openBluetoothSetting];
    } secondaryAction:^{
        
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

///======================蓝牙连接设置结束========================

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

//+ (NSData * _Nullable)serviceDataForUUID:(CBUUID *)serviceUUID
//                      fromAdvertisementData:(NSDictionary<NSString *, id> *)advertisementData
//{
//    if (!serviceUUID || !advertisementData) {
//        return nil;
//    }
//
//    NSDictionary<CBUUID *, NSData *> *serviceDataDict = [self parseServiceDataFromAdvertisementData:advertisementData];
//    return serviceDataDict[serviceUUID];
//}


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
    
    NSArray *macSegments = [standardMac componentsSeparatedByString:@":"];
    if (macSegments.count < 6) {
        NSMutableArray *fullSegments = [NSMutableArray array];
        // 补0段
        for (NSInteger i = 0; i < 6 - macSegments.count; i++) {
            [fullSegments addObject:@"00"];
        }
        // 拼接原有段
        [fullSegments addObjectsFromArray:macSegments];
        standardMac = [NSMutableString stringWithString:[fullSegments componentsJoinedByString:@":"]];
    }
    return standardMac;
}

#pragma 配网
///======================配网设置开始========================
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
        @"domain":@"124.71.207.93:8883",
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

///解析配网返回数据
- (NSData * _Nullable)extractValidJsonDataFromRawData:(NSData *)rawData
{
    if (!rawData || rawData.length < 4) {
        WPLog(@"❌ 原始数据为空或长度不足");
        return nil;
    }

    NSString *hexStr = [WPParseDataUtil bytesToHex:rawData];
    WPLog(@"🔍 原始16进制数据：%@", hexStr);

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
///======================配网设置结束========================

#pragma mark - 心跳包管理
///======================心跳设置开始========================
/// 启动心跳定时器（15秒一次）
- (void)startHeartbeatTimer
{
    // 先销毁已有定时器，避免重复
    [self stopHeartbeatTimer];
    
    // 仅在普通模式+设备已连接时启动
    if (_service != WPCOMMUNICATION_SERVICE || !self.connectedPeripheral) {
        WPLog(@"⚠️ 非普通模式/设备未连接，不启动心跳定时器");
        return;
    }
    
    // 创建定时器（主队列，避免子线程操作蓝牙）
    _heartbeatTimer = [NSTimer scheduledTimerWithTimeInterval:15.0
                                                      target:self
                                                    selector:@selector(sendHeartData)
                                                    userInfo:nil
                                                     repeats:YES];
    // 加入主运行循环，确保后台也能触发
    [[NSRunLoop mainRunLoop] addTimer:_heartbeatTimer forMode:NSRunLoopCommonModes];
    WPLog(@"✅ 心跳定时器已启动（15秒/次）");
}

/// 停止心跳定时器
- (void)stopHeartbeatTimer
{
    if (_heartbeatTimer) {
        [_heartbeatTimer invalidate];
        _heartbeatTimer = nil;
        WPLog(@"🛑 心跳定时器已停止");
    }
}

/// 发送心跳数据
- (void)sendHeartData
{
    NSDictionary *params = @{
        @"method": @"heartbeat",
        @"value": @"",
        @"length": @"0"
    };

    [self sendToDeviceData:params methods:@"heartbeat"];
}
///======================心跳设置结束========================


#pragma mark - 主动发送指令数据给设备
- (void)sendToDeviceData:(NSDictionary*)data methods:(NSString*)methods
{
    if (!self.writeCharacteristic) {
        WPLog(@"❌ 写入特征值未初始化，无法发送数据");
        return;
    }
    
    NSDictionary *params = @{
        @"payload": data,
    };
    
    WPLog(@"主动发送指令给设备，指令方法为：%@ \n发送原始数据为：%@", methods, params);
    
    NSJSONWritingOptions options = NSJSONWritingWithoutEscapingSlashes;
    NSError *error = nil;
    NSData *paramsData = [NSJSONSerialization dataWithJSONObject:params
                                                           options:options
                                                             error:&error];
    WPLog(@"✅ 发送数据：%@", paramsData);
    if (error) {
        WPLog(@"❌ 构造发送数据失败：%@", error.localizedDescription);
        return;
    }

    NSData *pduData = [WPParseDataUtil packTransPduForRequestWithJson:[[NSString alloc] initWithData:paramsData encoding:NSUTF8StringEncoding]
                                                              opcode:0x84
                                                     identification:0x01];
    WPLog(@"✅ 发送指令为%@的Pdu数据：%@", methods, pduData);
    [self writeData:pduData toCharacteristic:self.writeCharacteristic];
    WPLog(@"✅ 发送指令为%@数据包已发送，长度：%lu字节", methods, (unsigned long)pduData.length);
    
    if (_method == WPMethodStopConnect) {
        [self disConnnect];
    }
    if (_resCallBack) {
        _resCallBack(@{});
        _resCallBack = nil;
    }
}



#pragma mark - 处理外设广播数据
///======================广播数据开始========================
- (NSDictionary *)parseDeviceStatusFromHexString:(NSString *)hexStr
{
    // 数据长度是22位16进制（11字节）
    if (!hexStr || hexStr.length < 22) {
        return @{@"error": @"数据长度不足"};
    }
    
    // 拆分16进制为字节数组
    NSMutableArray *bytes = [NSMutableArray array];
    for (NSInteger i = 0; i < hexStr.length; i += 2) {
        NSRange range = NSMakeRange(i, MIN(2, hexStr.length - i));
        NSString *byteHex = [hexStr substringWithRange:range];
        NSScanner *scanner = [NSScanner scannerWithString:byteHex];
        unsigned int byteVal;
        [scanner scanHexInt:&byteVal];
        [bytes addObject:@(byteVal)];
    }
    
    NSInteger cmdType = [bytes[0] integerValue]; // 指令类型：1
    NSInteger subCmd = [bytes[1] integerValue];  // 子指令：0
    NSInteger workMode = [bytes[2] integerValue];// 工作模式：16
    
    // 解析小端序数值（下标9-10）
    NSInteger lowByte = [bytes[9] integerValue];
    NSInteger highByte = [bytes[10] integerValue];
    NSInteger coreValue = highByte * 256 + lowByte;
    NSString *coreValueStr = [NSString stringWithFormat:@"%ld", coreValue];
    NSString *battery = coreValueStr;
    if (coreValueStr.length > 2) {
        CGFloat coreDValue = coreValue/10;
        battery = [NSString stringWithFormat:@"%.f", coreDValue];
    }
    
    if (!WPStrIsNotEmpty(battery)) {
        battery = @"0.0";
    }
    NSDictionary *data = @{
        @"cmdType": @(cmdType),
        @"cmdDesc": @"",
        @"subCmd": @(subCmd),
        @"workMode": @(workMode),
        @"workModeDesc": workMode == 16 ? @"静音/低功耗模式" : [NSString stringWithFormat:@"未知模式(%ld)", workMode],
        @"coreValue": @(coreValue),
        @"battery": battery, // 电池电量（核心结论）
        @"isNormal": @(YES), // 设备是否正常
        @"extendData": @""
    };
    return data;
}
///======================广播数据结束========================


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

@end
