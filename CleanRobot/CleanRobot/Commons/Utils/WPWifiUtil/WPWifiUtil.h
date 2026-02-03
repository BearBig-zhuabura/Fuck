//
//  WPWifiUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface WPWifiUtil : NSObject

+ (instancetype)sharedUtil;

/// 获取当前连接的WiFi名称
/// @param completion 回调：wifiName=WiFi名称（无则nil），error=错误信息
- (void)getCurrentWiFiNameWithCompletion:(void(^)(NSString * _Nullable wifiName, NSError * _Nullable error))completion;


@end

NS_ASSUME_NONNULL_END
