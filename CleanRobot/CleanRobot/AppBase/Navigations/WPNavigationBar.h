//
//  WPNavigationBar.h
//  Weapon
//
//  Created by weaponChen on 2026/1/12.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface WPNavigationBar : UINavigationBar

/// 导航栏背景色（全局）
@property (nonatomic, strong) UIColor *globalBarTintColor;
/// 导航栏标题字体（全局）
@property (nonatomic, strong) UIFont *globalTitleFont;
/// 导航栏标题颜色（全局）
@property (nonatomic, strong) UIColor *globalTitleColor;
/// 导航栏按钮字体（全局）
@property (nonatomic, strong) UIFont *globalItemFont;
/// 导航栏按钮颜色（全局）
@property (nonatomic, strong) UIColor *globalItemColor;

@end

NS_ASSUME_NONNULL_END
