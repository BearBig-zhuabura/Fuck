//
//  WPDeviceUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/20.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface WPDeviceUtil : NSObject
///是否有刘海屏
+ (BOOL)hasNotch;
///是否有灵动岛
+ (BOOL)isDynamicIsland;
@end

NS_ASSUME_NONNULL_END
