//
//  WPDeviceUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/20.
//

#import "WPDeviceUtil.h"
#import "WPKeyWindowManager.h"

@implementation WPDeviceUtil
// 判断是否为刘海屏（iPhone X及以后）
+ (BOOL)hasNotch
{
    if (@available(iOS 11.0, *)) {
        UIWindow *window = [WPKeyWindowManager sharedWindow].keyWindow;
        return window.safeAreaInsets.top > 20.0;
    }
    return NO;
}

// 判断是否为灵动岛设备（iPhone 14 Pro及以后）
+ (BOOL)isDynamicIsland
{
    if (@available(iOS 16.0, *)) {
        return [self hasNotch] && [UIScreen mainScreen].nativeBounds.size.height > 2000; // 具体尺寸可以根据实际设备调整
    }
    return NO;
}
@end
