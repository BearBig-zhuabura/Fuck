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

+ (NSString *)timeStampToString:(NSTimeInterval)timeStamp format:(NSString *)format
{
    if (timeStamp <= 0) {
        WPLog(@"时间戳非法（<=0）");
        return [NSString stringWithFormat:@"%.f", timeStamp];
    }
    if (format == nil || [format isEqualToString:@""]) {
        WPLog(@"格式字符串为空，使用默认格式 yyyy-MM-dd hh:mm");
        format = @"yyyy-MM-dd hh:mm";
    }
    
    // 13位毫秒级 → 转为10位秒级
    NSTimeInterval interval = timeStamp;
    if (interval > 10000000000) { // 判定是否为13位毫秒级时间戳
        interval = interval / 1000.0;
    }
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:interval];
    if (!date) {
        WPLog(@"时间戳转NSDate失败");
        return [NSString stringWithFormat:@"%.f", timeStamp];
    }
    
    static NSDateFormatter *formatter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        formatter = [[NSDateFormatter alloc] init];
        formatter.locale = [NSLocale currentLocale];
        formatter.timeZone = [NSTimeZone systemTimeZone];
    });
    
    formatter.dateFormat = format;
    return [formatter stringFromDate:date];
}


///转换为时间戳
+ (NSNumber *)dateStringTo10BitTimeStamp:(NSString *)dateStr format:(NSString *)format
{
    // 解析日期字符串为NSDate
    NSDate *date = [self dateFromString:dateStr format:format];
    if (!date) return nil;
    NSTimeInterval timeInterval = [date timeIntervalSince1970];
    long long timeStamp10 = (long long)timeInterval;
    return @(timeStamp10);
}


/// 私有方法将字符串转为NSDate
+ (NSDate *)dateFromString:(NSString *)dateStr format:(NSString *)format
{
    if (dateStr == nil || [dateStr isEqualToString:@""] || format == nil || [format isEqualToString:@""]) {
        WPLog(@"日期字符串或格式为空，解析失败");
        return nil;
    }
    
    static NSDateFormatter *formatter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        formatter = [[NSDateFormatter alloc] init];
        formatter.locale = [NSLocale currentLocale];
        formatter.timeZone = [NSTimeZone systemTimeZone];
    });
    
    formatter.dateFormat = format;
    NSDate *date = [formatter dateFromString:dateStr];
    if (!date) {
        WPLog(@"日期字符串格式不匹配，解析失败（字符串：%@，格式：%@）", dateStr, format);
    }
    
    return date;
}

@end
