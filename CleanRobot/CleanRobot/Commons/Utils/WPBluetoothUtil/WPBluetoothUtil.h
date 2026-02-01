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
- (void)checkBluetoothWithType:(NSInteger)type;
- (void)stopScan;

@property(nonatomic, weak)id<WPBluetoothUtilDelegate>delegate;

@end

NS_ASSUME_NONNULL_END
