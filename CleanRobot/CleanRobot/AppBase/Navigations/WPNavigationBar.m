//
//  WPNavigationBar.m
//  Weapon
//
//  Created by weaponChen on 2026/1/12.
//

#import "WPNavigationBar.h"

@implementation WPNavigationBar

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setupDefaultStyle];
    }
    return self;
}

- (void)awakeFromNib
{
    [super awakeFromNib];
    [self setupDefaultStyle];
}

- (void)setupDefaultStyle
{
    // 默认样式配置
    _globalBarTintColor = [UIColor whiteColor];
    _globalTitleFont = [UIFont systemFontOfSize:18 weight:UIFontWeightMedium];
    _globalTitleColor = [UIColor blackColor];
    _globalItemFont = [UIFont systemFontOfSize:16 weight:UIFontWeightRegular];
    _globalItemColor = [UIColor blackColor];
    
    // 应用默认样式
    [self applyGlobalStyle];
}

- (void)applyGlobalStyle
{
    // 设置背景色
    self.barTintColor = self.globalBarTintColor;
    // 去除半透明效果（避免样式错乱）
    self.translucent = NO;
    // 隐藏底部阴影线
    self.shadowImage = [UIImage new];
    [self setBackgroundImage:[UIImage new] forBarMetrics:UIBarMetricsDefault];
    
    // 设置标题样式
    [self setTitleTextAttributes:@{
        NSFontAttributeName: self.globalTitleFont,
        NSForegroundColorAttributeName: self.globalTitleColor
    }];
    // 设置按钮样式（返回按钮/自定义按钮）
    [[UIBarButtonItem appearanceWhenContainedInInstancesOfClasses:@[self.class]] setTitleTextAttributes:@{
        NSFontAttributeName: self.globalItemFont,
        NSForegroundColorAttributeName: self.globalItemColor
    } forState:UIControlStateNormal];
    [[UIBarButtonItem appearanceWhenContainedInInstancesOfClasses:@[self.class]] setTitleTextAttributes:@{
        NSFontAttributeName: self.globalItemFont,
        NSForegroundColorAttributeName: [self.globalItemColor colorWithAlphaComponent:0.6]
    } forState:UIControlStateDisabled];
}

// 重写setter方法，修改样式后立即生效
- (void)setGlobalBarTintColor:(UIColor *)globalBarTintColor
{
    _globalBarTintColor = globalBarTintColor;
    self.barTintColor = globalBarTintColor;
}

- (void)setGlobalTitleFont:(UIFont *)globalTitleFont
{
    _globalTitleFont = globalTitleFont;
    [self setTitleTextAttributes:@{
        NSFontAttributeName: globalTitleFont,
        NSForegroundColorAttributeName: self.globalTitleColor
    }];
}

- (void)setGlobalTitleColor:(UIColor *)globalTitleColor
{
    _globalTitleColor = globalTitleColor;
    [self setTitleTextAttributes:@{
        NSFontAttributeName: self.globalTitleFont,
        NSForegroundColorAttributeName: globalTitleColor
    }];
}

- (void)setGlobalItemFont:(UIFont *)globalItemFont
{
    _globalItemFont = globalItemFont;
    [[UIBarButtonItem appearanceWhenContainedInInstancesOfClasses:@[self.class]] setTitleTextAttributes:@{
        NSFontAttributeName: globalItemFont,
        NSForegroundColorAttributeName: self.globalItemColor
    } forState:UIControlStateNormal];
}

- (void)setGlobalItemColor:(UIColor *)globalItemColor
{
    _globalItemColor = globalItemColor;
    [[UIBarButtonItem appearanceWhenContainedInInstancesOfClasses:@[self.class]] setTitleTextAttributes:@{
        NSFontAttributeName: self.globalItemFont,
        NSForegroundColorAttributeName: globalItemColor
    } forState:UIControlStateNormal];
}

@end
