//
//  WPBluetoothUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/31.
//

#import <Foundation/Foundation.h>
#import <CoreBluetooth/CoreBluetooth.h>

NS_ASSUME_NONNULL_BEGIN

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


///设备基本信息
//- (void)wpBluetoothUtilDelegateWithDeviceBaseInfo:(NSDictionary*)data;

@end

@interface WPBluetoothUtil : NSObject

/// 单例实例
+ (instancetype)sharedUtil;
///检测蓝牙的状态
///type  1表示握手/配网模式  2表示普通模式
- (void)checkBluetoothWithType:(NSInteger)type deviceSN:(NSString*)deviceSN;
- (void)stopScan;
- (void)connectDeviceWithPeripheral:(CBPeripheral *)peripheral;
- (void)setDeviceWifiWithPeripheral:(CBPeripheral *)peripheral did:(NSString*)did wifiSSId:(NSString*)wifiSSId wifiPwd:(NSString*)wifiPwd uid:(NSString*)uid;
@property(nonatomic, weak)id<WPBluetoothUtilDelegate>delegate;

@end

NS_ASSUME_NONNULL_END
