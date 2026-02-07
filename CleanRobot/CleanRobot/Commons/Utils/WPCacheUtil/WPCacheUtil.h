//
//  WPCacheUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/7.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface WPCacheUtil : NSObject
/// 获取App所有缓存大小（单位：MB）
/// @param completion 回调返回缓存大小（double类型），主线程执行
+ (void)getCacheSizeInMBWithCompletion:(void(^)(double cacheSize))completion;

/// 清除App所有缓存
/// @param completion 回调返回清除结果（BOOL：YES成功/NO失败）和错误信息，主线程执行
+ (void)clearAllCacheWithCompletion:(void(^)(BOOL success, NSError * _Nullable error))completion;
@end

NS_ASSUME_NONNULL_END
