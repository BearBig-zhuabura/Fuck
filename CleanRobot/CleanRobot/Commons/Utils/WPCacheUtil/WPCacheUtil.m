//
//  WPCacheUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/7.
//

#import "WPCacheUtil.h"

@implementation WPCacheUtil

+ (NSString *)getCachePath
{
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES);
    NSString *cachePath = [paths firstObject];
    return cachePath;
}

#pragma mark - 获取缓存大小
+ (void)getCacheSizeInMBWithCompletion:(void(^)(double cacheSize))completion
{
    if (!completion) return;
    
    NSString *cachePath = [self getCachePath];
    double totalSize = 0;
        
    NSFileManager *fileManager = [NSFileManager defaultManager];
    if ([fileManager fileExistsAtPath:cachePath]) {
        NSArray *contents = [fileManager contentsOfDirectoryAtPath:cachePath error:nil];
        for (NSString *item in contents) {
            NSString *fullPath = [cachePath stringByAppendingPathComponent:item];
            long long fileSize = [fileManager attributesOfItemAtPath:fullPath error:nil].fileSize;
            if (fileSize) {
                totalSize += fileSize / (1024.0 * 1024.0);
            }
        }
    }
    completion(totalSize);
}

#pragma mark - 清除所有缓存
+ (void)clearAllCacheWithCompletion:(void(^)(BOOL success, NSError * _Nullable error))completion
{
    if (!completion) return;
    
    NSString *cachePath = [self getCachePath];
        NSFileManager *fileManager = [NSFileManager defaultManager];
        
        if ([fileManager fileExistsAtPath:cachePath]) {
            NSArray *contents = [fileManager contentsOfDirectoryAtPath:cachePath error:nil];
            for (NSString *item in contents) {
                NSString *fullPath = [cachePath stringByAppendingPathComponent:item];
                NSError *error;
                if (![fileManager removeItemAtPath:fullPath error:&error]) {
                    WPLog(@"清除缓存失败: %@", error.localizedDescription);
                    completion(NO, error);
                }
            }
            return completion(YES, nil);
        }
        return completion(YES, nil);
}

@end
