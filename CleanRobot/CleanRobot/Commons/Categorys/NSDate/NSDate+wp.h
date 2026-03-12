//
//  NSDate+wp.h
//  CleanRobot
//
//  Created by weaponChen on 2026/3/12.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSDate (wp)
/// 获取当前时间的13位毫秒级时间戳
+ (NSNumber *)current13BitTimeStamp;
@end

NS_ASSUME_NONNULL_END
