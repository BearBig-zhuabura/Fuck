//
//  NSDate+wp.h
//  CleanRobot
//
//  Created by weaponChen on 2026/3/12.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSDate (wp)

/// 获取当前时间的10位时间戳
+ (NSNumber *)current10BitTimeStamp;

/// 获取当前时间的13位毫秒级时间戳
+ (NSNumber *)current13BitTimeStamp;

/// 【快捷方法】获取当前时间（默认格式：yyyy-MM-dd HH:mm:ss）
+ (NSString *)currentTimes;

/// @param format 时间格式字符串（如 @"yyyy-MM-dd HH:mm:ss"、 @"yyyy年MM月dd日 HH时mm分ss秒"、@"yyyyMMddHHmmss"等）
/// @return 格式化后的时间字符串，format为空时返回默认格式结果
+ (NSString *)currentTimesWithFormat:(NSString *)format;


/// 自定义格式将时间戳转为字符串
/// @param timeStamp 时间戳（10位/13位）
/// @param format 自定义格式（如@"yyyy-MM-dd HH:mm"为24小时制）
/// @return 格式化后的字符串，失败返回nil
+ (NSString *)timeStampToString:(NSTimeInterval)timeStamp format:(NSString *)format;

///转换为时间戳
/// @param dateStr 时间字符串
/// @param format 自定义格式（如@"yyyy-MM-dd HH:mm"为24小时制）
/// @return 时间戳
+ (NSNumber *)dateStringTo10BitTimeStamp:(NSString *)dateStr format:(NSString *)format;
@end

NS_ASSUME_NONNULL_END
