//
//  Macro_Device.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/11.
//
#import <UIKit/UIKit.h>
#ifndef Macro_Device_h
#define Macro_Device_h


/*********************************************************************************/
/*               AppVersion             */
/*********************************************************************************/
#define APP_VERSON [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"]


/*********************************************************************************/
/*               screenSize             */
/*********************************************************************************/
// 屏幕宽高（随横竖屏变化）
#define Screen_W               [[UIScreen mainScreen] bounds].size.width
#define Screen_H               [[UIScreen mainScreen] bounds].size.height
#define Fit_Screen_W(w) ((w) * ([UIScreen mainScreen].bounds.size.width) / 375.f)

// 设备物理宽高（不随横竖屏变化）
#define Device_Screen_W        (IS_LANDSCAPE ? Screen_H : Screen_W)
#define Device_Screen_H        (IS_LANDSCAPE ? Screen_W : Screen_H)
// 是否横竖屏
// 用户界面横屏了才会返回YES
#define IS_LANDSCAPE UIInterfaceOrientationIsLandscape([[UIApplication sharedApplication] statusBarOrientation])
// 无论支不支持横屏，只要设备横屏了，就会返回YES
#define IS_DEVICE_LANDSCAPE UIDeviceOrientationIsLandscape([[UIDevice currentDevice] orientation])


/*********************************************************************************/
/*               系统版本适配             */
/*********************************************************************************/
// 安全获取系统版本（避免版本号带字母导致float转换失败）
static inline CGFloat SystemVersion(void) {
    static CGFloat version = 0;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSString *versionStr = [UIDevice currentDevice].systemVersion;
        NSArray *components = [versionStr componentsSeparatedByString:@"."];
        if (components.count > 0) {
            version = [components[0] floatValue];
            if (components.count > 1) {
                version += [components[1] floatValue] / 100.0;
            }
        }
    });
    return version;
}

#define SYSTEM_VERSION         SystemVersion()

#define iOS_14                 (SYSTEM_VERSION >= 14.0  && SYSTEM_VERSION < 15.0)
#define iOS_15                 (SYSTEM_VERSION >= 15.0  && SYSTEM_VERSION < 16.0)
#define iOS_16                 (SYSTEM_VERSION >= 16.0  && SYSTEM_VERSION < 17.0)
#define iOS_17                 (SYSTEM_VERSION >= 17.0  && SYSTEM_VERSION < 18.0)
#define iOS_18                 (SYSTEM_VERSION >= 18.0  && SYSTEM_VERSION < 19.0)
#define iOS_26                 (SYSTEM_VERSION >= 26.0  && SYSTEM_VERSION < 27.0)

#define iOS_15_Later           (SYSTEM_VERSION >= 15.0)
#define iOS_16_Later           (SYSTEM_VERSION >= 16.0)
#define iOS_17_Later           (SYSTEM_VERSION >= 17.0)
#define iOS_18_Later           (SYSTEM_VERSION >= 18.0)
#define iOS_26_Later           (SYSTEM_VERSION >= 26.0)


// 屏幕分辨率
static inline CGSize ScreenNativeSize(void) {
    return [[UIScreen mainScreen] currentMode].size;
}

// 基础机型判断
#define IS_iPhone_4_7_Inch     (CGSizeEqualToSize(ScreenNativeSize(), CGSizeMake(750, 1334)))  // iPhone 6/7/8/SE2/SE3
#define IS_iPhone_5_5_Inch     (CGSizeEqualToSize(ScreenNativeSize(), CGSizeMake(1242, 2208))) // iPhone 6+/7+/8+
#define IS_iPhone_5_8_Inch     (CGSizeEqualToSize(ScreenNativeSize(), CGSizeMake(1125, 2436))) // iPhone X/XS/11 Pro
#define IS_iPhone_6_1_Inch_XR  (CGSizeEqualToSize(ScreenNativeSize(), CGSizeMake(828, 1792)))  // iPhone XR/11
#define IS_iPhone_6_5_Inch     (CGSizeEqualToSize(ScreenNativeSize(), CGSizeMake(1242, 2688))) // iPhone XS Max/11 Pro Max

// iPhone 12/13/14/15 系列
#define IS_iPhone_12_13_Mini   (CGSizeEqualToSize(ScreenNativeSize(), CGSizeMake(1080, 2340))) // 12/13 Mini（5.4吋）
#define IS_iPhone_12_13_14     (CGSizeEqualToSize(ScreenNativeSize(), CGSizeMake(1170, 2532))) // 12/13/14（6.1吋）
#define IS_iPhone_12_13_ProMax (CGSizeEqualToSize(ScreenNativeSize(), CGSizeMake(1284, 2778))) // 12/13 Pro Max（6.7吋）
#define IS_iPhone_14_Plus      (CGSizeEqualToSize(ScreenNativeSize(), CGSizeMake(1284, 2778))) // 14 Plus（6.7吋）
#define IS_iPhone_14_Pro       (CGSizeEqualToSize(ScreenNativeSize(), CGSizeMake(1179, 2556))) // 14 Pro（6.1吋）
#define IS_iPhone_14_ProMax    (CGSizeEqualToSize(ScreenNativeSize(), CGSizeMake(1290, 2796))) // 14 Pro Max（6.7吋）
#define IS_iPhone_15_15_Plus   (CGSizeEqualToSize(ScreenNativeSize(), CGSizeMake(1179, 2556)) || CGSizeEqualToSize(ScreenNativeSize(), CGSizeMake(1290, 2796))) // 15/15 Plus
#define IS_iPhone_15_Pro_ProMax (CGSizeEqualToSize(ScreenNativeSize(), CGSizeMake(1179, 2556)) || CGSizeEqualToSize(ScreenNativeSize(), CGSizeMake(1290, 2796))) // 15 Pro/Pro Max

// 状态栏高度
#define StatusBar_H            (IS_iPhone_4_7_Inch?20:44)
// 导航栏高度
#define NavigationBar_H        (StatusBar_H>20?98:64)
// tabBar高度
#define TabBar_H           (StatusBar_H>20?83:49)



#endif /* Macro_Device_h */
