//
//  WPBluetoothUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/31.
//

#import <Foundation/Foundation.h>
#import <CoreBluetooth/CoreBluetooth.h>

NS_ASSUME_NONNULL_BEGIN

// 当前蓝牙模式
typedef NS_ENUM(NSInteger, WPBluetoothConnectService) {
    WPNETWORK_SERVICE = 0,  // 配网服务
    WPCOMMUNICATION_SERVICE = 1,  // 普通服务
};

// 当前执行的操作method
typedef NS_ENUM(NSInteger, WPMethod) {
    WPMethodHeartbeat = 0,          // 心跳包
    WPMethodStartCleaning = 1,      // 切换主模式 即开始清洁
    WPMethodStopCleaning = 2,       // 停止清洁
    WPMethodSwitchMode = 3,         // 切换主模式和清洁模式
    WPMethodGetCleanPre = 4,        // 获取设备清洁偏好
    WPMethodGetCleanParams = 5,     // 获取出水挂岸参数
    WPMethodSetCleanParams = 6,     // 设置出水挂岸参数
    WPMethodSetCleanLog = 7,        // 设置出水挂岸参数
    WPMethodGetDev = 8,             // 获取设备信息
    WPMethodGetMap = 9,             // 获取当前地图信息
    WPMethodGetMapList = 10,        // 获取地图列表
    WPMethodGetMapSwitchMap = 11,   // 切换地图
    WPMethodGetMapDeleteMap = 12,   // 删除地图
    WPMethodOTAUpgrade = 13,        // OTA升级
    WPMethodGetRollerBrush = 14,    //  查询滚刷耐久以及更换时间
    WPMethodGetUltraFineFilter = 15,// 查询超细滤网耐久以及更换时间
    WPMethodGetCaterpillarTread = 16,// 查询履带耐久以及更换时间
    WPMethodResetBrush = 17,        // 重置滚刷耐久和当前更换时间
    WPMethodResetFilter = 18,       // 重置超细滤网耐久和当前更换时间
    WPMethodResetTread = 19,        // 重置履带耐久和当前更换时间
    WPMethodResetScan = 20,         // 雷达擦拭次数重置
    WPMethodResetCamera = 21,       // 摄像头擦拭次数重置
    WPMethodStopConnect = 99,       //断开连接
};

typedef void(^WPSendDataToDeviceCallBack)(NSDictionary *result);

@protocol WPBluetoothUtilDelegate <NSObject>

@optional

/// 蓝牙连接状态
- (void)wpBluetoothUtilDelegateWithConnectState:(CBManagerState)state;


/// 扫描到的符合特征的设备
- (void)wpBluetoothUtilDelegateWithScanDevices:(NSArray*)devices;

///连接设备是否成功
- (void)wpBluetoothUtilDelegateWithConnectDeviceSuccess:(BOOL)isSuccess;

///发送握手数据是否成功
- (void)wpBluetoothUtilDelegateWithSendHandDataSuccess:(BOOL)isSuccess did:(NSString*)did;

///发送配网数据是否成功
- (void)wpBluetoothUtilDelegateWithSendSetWifiDataSuccess:(BOOL)isSuccess;


///设备基本信息回调
- (void)wpBluetoothUtilDelegateWithGetDeviceBaseInfoRes:(NSDictionary*)data;

@end

@interface WPBluetoothUtil : NSObject

/// 单例实例
+ (instancetype)sharedUtil;

/// 获取蓝牙是否连接成功
- (BOOL)getBluetoothIsConnectSuccess;

///检测蓝牙的状态
- (void)checkBluetoothWithService:(WPBluetoothConnectService)service deviceSN:(NSString*)deviceSN;

///停止扫描设备
- (void)stopScan;

///连接设备
- (void)connectDeviceWithPeripheral:(CBPeripheral *)peripheral;

///设备配网
- (void)setDeviceWifiWithPeripheral:(CBPeripheral *)peripheral did:(NSString*)did wifiSSId:(NSString*)wifiSSId wifiPwd:(NSString*)wifiPwd uid:(NSString*)uid;

/////断开连接
//- (void)stopConnectDeviceWithRes:(WPSendDataToDeviceCallBack)result;
//
/////设备开始清洁
//- (void)deviceStartCleaningWithData:(NSDictionary *)data res:(WPSendDataToDeviceCallBack)result;
//
/////设备停止清洁
//- (void)deviceStopCleaningWithRes:(WPSendDataToDeviceCallBack)result;
//
/////设置设备清洁模式模式
//- (void)deviceSwitchModeWithData:(NSDictionary*)data res:(WPSendDataToDeviceCallBack)result;
//
/////设备清洁偏好获取
//- (void)getDeviceCleanPreWithRes:(WPSendDataToDeviceCallBack)result;
//
/////设备出水挂岸参数获取
//- (void)getDeviceCleanParamsWithRes:(WPSendDataToDeviceCallBack)result;
/////设备出水挂岸参数设置
//- (void)setDeviceCleanParamsWithData:(NSDictionary*)data res:(WPSendDataToDeviceCallBack)result;
//
/////设备清洁日志获取
//- (void)getDeviceCleanLogWithRes:(WPSendDataToDeviceCallBack)result;
//
/////设备信息获取
//- (void)getDeviceDEVWithRes:(WPSendDataToDeviceCallBack)result;
//
/////当前地图信息获取
//- (void)getMapWithRes:(WPSendDataToDeviceCallBack)result;
//
/////地图列表获取
//- (void)getMapListWithRes:(WPSendDataToDeviceCallBack)result;
//
/////切换地图
//- (void)switchMapWithData:(NSDictionary*)data res:(WPSendDataToDeviceCallBack)result;
//
/////删除地图
//- (void)deleteMapWithData:(NSDictionary*)data res:(WPSendDataToDeviceCallBack)result;
//
/////OTA升级
//- (void)otaUpgradeWithData:(NSDictionary*)data res:(WPSendDataToDeviceCallBack)result;
//
//
/////耗材滚刷耐久及更换时间获取
//- (void)getRollerBrushWithRes:(WPSendDataToDeviceCallBack)result;
/////耗材滚刷耐久及当前更换时间重置
//- (void)setRollerBrushWithData:(NSDictionary*)data res:(WPSendDataToDeviceCallBack)result;
//
/////超细滤网耐久及更换时间获取
//- (void)getUltraFineFilterWithRes:(WPSendDataToDeviceCallBack)result;
/////超细滤网耐久及当前更换时间重置
//- (void)setUltraFineFilterWithData:(NSDictionary*)data res:(WPSendDataToDeviceCallBack)result;
//
/////履带耐久及更换时间获取
//- (void)getCaterpillarTreadWithRes:(WPSendDataToDeviceCallBack)result;
/////履带耐久及当前更换时间重置
//- (void)setCaterpillarTreadWithData:(NSDictionary*)data res:(WPSendDataToDeviceCallBack)result;
//
/////擦拭雷达次数重置
//- (void)setScanWithRes:(WPSendDataToDeviceCallBack)result;
//
/////擦拭摄像头次数重置
//- (void)setCameraWithRes:(WPSendDataToDeviceCallBack)result;


/// 发送指令数据到设备
/// data 指令数据
/// methods 指令方法
/// result 发送后收到设备的回调
- (void)sendToDeviceData:(NSDictionary*)data methods:(NSString*)methods result:(WPSendDataToDeviceCallBack)result;


@property(nonatomic, weak)id<WPBluetoothUtilDelegate>delegate;

@end

NS_ASSUME_NONNULL_END
