//
//  NSDate+wp.m
//  CleanRobot
//
//  Created by weaponChen on 2026/3/12.
//

#import "NSDate+wp.h"

@implementation NSDate (wp)

///10位
+ (NSNumber *)current10BitTimeStamp
{
    NSTimeInterval timeInterval = [[NSDate date] timeIntervalSince1970];
    long long milliSeconds = (long long)(timeInterval);
    return @(milliSeconds);
}

///获取13位时间戳
+ (NSNumber *)current13BitTimeStamp
{
    NSTimeInterval timeInterval = [[NSDate date] timeIntervalSince1970];
    long long milliSeconds = (long long)(timeInterval * 1000.0);
    return @(milliSeconds);
}

/// 获取当前时间（默认格式：yyyy-MM-dd HH:mm:ss）
+ (NSString *)currentTimes
{
    return [self currentTimesWithFormat:@"yyyy-MM-dd HH:mm:ss"];
}

+ (NSString *)currentTimesWithFormat:(NSString *)format
{
    NSString *finalFormat = (format && ![format isEqualToString:@""]) ? format : @"yyyy-MM-dd HH:mm:ss";
    static NSDateFormatter *formatter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        formatter = [[NSDateFormatter alloc] init];
        formatter.locale = [NSLocale currentLocale];
        formatter.timeZone = [NSTimeZone systemTimeZone];
    });
    formatter.dateFormat = finalFormat;
    NSString *timeString = [formatter stringFromDate:[NSDate date]];
    
    if (!format || [format isEqualToString:@""]) {
        WPLog(@"传入的format为空，已使用默认格式：yyyy-MM-dd HH:mm:ss");
    }
    
    return timeString;
}

@end
