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
    WPMethodStopConnect = 99,       //断开连接
};


@protocol WPBluetoothUtilDelegate <NSObject>

@optional
/// 扫描到的符合特征的设备
- (void)wpBluetoothUtilDelegateWithScanDevices:(NSArray*)devices;

///连接设备是否成功
- (void)wpBluetoothUtilDelegateWithConnectDeviceSuccess:(BOOL)isSuccess;

///发送握手数据是否成功
- (void)wpBluetoothUtilDelegateWithSendHandDataSuccess:(BOOL)isSuccess did:(NSString*)did;

///发送配网数据是否成功
- (void)wpBluetoothUtilDelegateWithSendSetWifiDataSuccess:(BOOL)isSuccess;


@end

@interface WPBluetoothUtil : NSObject

/// 单例实例
+ (instancetype)sharedUtil;

///检测蓝牙的状态
- (void)checkBluetoothWithService:(WPBluetoothConnectService)service deviceSN:(NSString*)deviceSN;

///停止扫描设备
- (void)stopScan;

///连接设备
- (void)connectDeviceWithPeripheral:(CBPeripheral *)peripheral;

///断开连接
- (void)stopConnectDevice;

///设备配网
- (void)setDeviceWifiWithPeripheral:(CBPeripheral *)peripheral did:(NSString*)did wifiSSId:(NSString*)wifiSSId wifiPwd:(NSString*)wifiPwd uid:(NSString*)uid;

///设备开始清洁
- (void)deviceStartCleaningWithData:(NSDictionary *)data;

///设备停止清洁
- (void)deviceStopCleaning;

///设置设备清洁模式模式
- (void)deviceSwitchModeWithData:(NSDictionary*)data;

///设备清洁偏好获取
- (void)getDeviceCleanPre;

///设备出水挂岸参数获取
- (void)getDeviceCleanParams;
///设备出水挂岸参数设置
- (void)setDeviceCleanParamsWithData:(NSDictionary*)data;

///设备清洁日志获取
- (void)getDeviceCleanLog;

@property(nonatomic, weak)id<WPBluetoothUtilDelegate>delegate;

@end

NS_ASSUME_NONNULL_END
