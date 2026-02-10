//
//  WPBaseViewController.m
//  Weapon
//
//  Created by weaponChen on 2026/1/12.
//

#import "WPBaseViewController.h"
#import "WPBaseNavigationController.h"

@interface WPBaseViewController ()

@end

@implementation WPBaseViewController

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.isPopGestureEnabled = YES;
    self.isNavBarHidden = NO;
    self.view.backgroundColor = Color_MainBg;
}

// 页面即将显示时，主动更新导航栏样式（防止样式错乱）
- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    // 触发导航控制器更新样式
    if ([self.navigationController isKindOfClass:[WPBaseNavigationController class]]) {
        WPBaseNavigationController *baseNav = (WPBaseNavigationController *)self.navigationController;
        [baseNav updateNavigationBarStyleWithCurrentVC:self];
    }
}



@end
