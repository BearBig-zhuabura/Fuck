//
//  WPBaseViewController.h
//  Weapon
//
//  Created by weaponChen on 2026/1/12.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

static NSInteger pageSize = 10;

@interface WPBaseViewController : UIViewController

#pragma mark - 导航栏样式自定义属性
/// 导航栏背景色（nil则使用全局样式）
@property (nonatomic, strong, nullable) UIColor *navBarBgColor;
/// 导航栏标题颜色（nil则使用全局样式）
@property (nonatomic, strong, nullable) UIColor *navBarTitleColor;
/// 导航栏标题字体（nil则使用全局样式）
@property (nonatomic, strong, nullable) UIFont *navBarTitleFont;
/// 导航栏按钮/返回箭头颜色（nil则使用全局样式）
@property (nonatomic, strong, nullable) UIColor *navBarTintColor;
/// 是否隐藏导航栏（默认NO）
@property (nonatomic, assign) BOOL isNavBarHidden;

#pragma mark - 侧滑手势控制
/// 是否开启侧滑返回手势（默认YES）
@property (nonatomic, assign) BOOL isPopGestureEnabled;

@end

NS_ASSUME_NONNULL_END
