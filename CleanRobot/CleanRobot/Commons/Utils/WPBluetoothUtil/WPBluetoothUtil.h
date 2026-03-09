//
//  WPBluetoothUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/31.
//

#import <Foundation/Foundation.h>
#import <CoreBluetooth/CoreBluetooth.h>

NS_ASSUME_NONNULL_BEGIN

// 当前执行的操作method
typedef NS_ENUM(NSInteger, WPMethod) {
    WPMethodHandShake = 0,  // 握手
    WPMethodSetNetwork = 1, // 配网
    WPMethodChangeMode = 2,  // 切换主模式
    WPMethodChangeCleanMode = 3,  // 切换清洁模式
    WPMethodCancelConnect = 99, //断开连接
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
///type  1表示握手/配网模式  2表示普通模式
- (void)checkBluetoothWithType:(NSInteger)type deviceSN:(NSString*)deviceSN;
///停止扫描设备
- (void)stopScan;
///连接设备
- (void)connectDeviceWithPeripheral:(CBPeripheral *)peripheral;
///断开连接
- (void)stopConnectDevice;
///设备配网
- (void)setDeviceWifiWithPeripheral:(CBPeripheral *)peripheral did:(NSString*)did wifiSSId:(NSString*)wifiSSId wifiPwd:(NSString*)wifiPwd uid:(NSString*)uid;
///设置设备模式
- (void)setDeviceModeWithData:(NSDictionary*)data;
@property(nonatomic, weak)id<WPBluetoothUtilDelegate>delegate;

@end

NS_ASSUME_NONNULL_END
