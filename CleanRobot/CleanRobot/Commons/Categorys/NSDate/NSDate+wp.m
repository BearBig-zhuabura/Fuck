//
//  NSDate+wp.m
//  CleanRobot
//
//  Created by weaponChen on 2026/3/12.
//

#import "NSDate+wp.h"

@implementation NSDate (wp)

///获取13位时间戳
+ (NSNumber *)current13BitTimeStamp
{
    NSTimeInterval timeInterval = [[NSDate date] timeIntervalSince1970];
    long long milliSeconds = (long long)(timeInterval * 1000.0);
    return @(milliSeconds);
}

@end
