//
//  WPWifiUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>
NS_ASSUME_NONNULL_BEGIN

@interface WPWifiUtil : NSObject <CLLocationManagerDelegate>

/// 单例方法，获取全局唯一实例
+ (instancetype)sharedUtil;

/**
 获取当前连接的WiFi信息（iOS 15+）
 @param completion 回调Block，返回WiFi名称、BSSID和错误信息
 - ssid: WiFi名称（未连接/无权限时为nil）
 - bssid: WiFi的BSSID（未连接/无权限时为nil）
 - error: 错误信息（成功时为nil）
 */
- (void)getCurrentWiFiInfoWithCompletion:(void (^)(NSString * _Nullable ssid, NSString * _Nullable bssid, NSError * _Nullable error))completion;

@end

NS_ASSUME_NONNULL_END
