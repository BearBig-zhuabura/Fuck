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

- (void)wpBluetoothUtilDelegateWithScanDeviceRes:(NSArray*)devices;

@end

@interface WPBluetoothUtil : NSObject

/// 单例实例
+ (instancetype)sharedUtil;
///检测蓝牙的状态
///type  1表示握手/配网模式  2表示普通模式
- (void)checkBluetoothWithType:(NSInteger)type;
- (void)stopScan;

@property(nonatomic, weak)id<WPBluetoothUtilDelegate>delegate;

@end

NS_ASSUME_NONNULL_END
