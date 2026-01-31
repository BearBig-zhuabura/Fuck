//
//  WPTabBarController.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/16.
//

#import "WPTabBarController.h"
#import "WPBaseNavigationController.h"
#import "CRRobotsVC.h"
#import "CRMeVC.h"

@interface WPTabBarController ()<UITabBarControllerDelegate, WPBaseNavigationControllerDelegate>
{
    CGFloat _v;
}
@property (nonatomic, strong) UIView *customTabBar;
@property (nonatomic, strong) UIButton *robotBtn;
@property (nonatomic, strong) UIButton *meBtn;
@end

@implementation WPTabBarController

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.delegate = self;
    _v = SYSTEM_VERSION;
    [self setSubView];
    [self checkTabBarHidden];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    CRRobotsVC *robotsVC = [CRRobotsVC new];
    WPBaseNavigationController *robotsNVC = [[WPBaseNavigationController alloc] initWithRootViewController:robotsVC];
    [self addChildViewController:robotsNVC];
    
    CRMeVC *meVC = [CRMeVC new];
    WPBaseNavigationController *meNVC = [[WPBaseNavigationController alloc] initWithRootViewController:meVC];
    [self addChildViewController:meNVC];
    
    if (_v < 26) {
        robotsNVC.navDelegate = self;
        meNVC.navDelegate = self;
    }else{
        robotsNVC.tabBarItem.image = [Image(@"robot") imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
        robotsNVC.tabBarItem.selectedImage = [Image(@"robot_sel_2") imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
        meNVC.tabBarItem.image = [Image(@"me") imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
        meNVC.tabBarItem.selectedImage = [Image(@"me_sel_2") imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    }
}

#pragma mark - System Delegate
-(void)tabBarController:(UITabBarController *)tabBarController didSelectViewController:(UIViewController *)viewController
{
//    if ([tabBarController.selectedViewController isEqual:[LhkhBaseViewController class]]) {
//        // 判断再次选中的是否为当前的控制器
//        if ([viewController isEqual:tabBarController.selectedViewController]) {
//            // 执行操作
//
//        }
//    }
}

//这个是UITabBarController的代理方法
- (BOOL)tabBarController:(UITabBarController *)tabBarController shouldSelectViewController:(UIViewController *)viewController
{
    //判断哪个界面要需要再次点击刷新，这里以第一个VC为例
//    if ([tabBarController.selectedViewController isEqual:[LhkhBaseViewController class]]) {
//        // 判断再次选中的是否为当前的控制器
//        if ([viewController isEqual:tabBarController.selectedViewController]) {
//            // 执行操作
//            return NO;
//        }
//    }
    return YES;
}

#pragma mark - Custom Delegate
#pragma WPBaseNavigationControllerDelegate
// 收到push通知：隐藏自定义TabBar
- (void)navigationControllerDidPush:(WPBaseNavigationController *)nav
{
    if (_v < 26) {
        self.tabBar.hidden = YES;
        self.customTabBar.hidden = YES;
    }
}

// 收到pop通知：不再直接处理TabBar显示/隐藏，由navigationControllerDidShowViewController统一处理
- (void)navigationControllerDidPop:(WPBaseNavigationController *)nav
{
    // 导航控制器pop操作完成后，会触发navigationControllerDidShowViewController，由该方法统一处理TabBar显示/隐藏
}

// 视图控制器显示完成后，根据当前视图控制器层级判断是否显示TabBar
- (void)navigationControllerDidShowViewController:(WPBaseNavigationController *)nav
{
    if (_v < 26) {
        // 对于iOS 26以下，根据是否为根控制器来判断是否显示自定义TabBar
        if (nav.viewControllers.count == 1) {
            // 根控制器 → 显示自定义TabBar
            self.tabBar.hidden = YES;
            self.customTabBar.hidden = NO;
        } else {
            // 非根控制器 → 隐藏自定义TabBar
            self.tabBar.hidden = YES;
            self.customTabBar.hidden = YES;
        }
    } else {
        // 对于iOS 26以上，使用系统TabBar，由系统自动管理显示/隐藏
        self.tabBar.hidden = NO;
        self.customTabBar.hidden = YES;
    }
}

#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods

- (void)checkTabBarHidden
{
    if (_v < 26.0) {
        self.tabBar.hidden = YES;
        [self setupCustomTabBar];
    }else{
        self.tabBar.hidden = NO;
    }
}


#pragma mark - 设置自定义 TabBar

- (void)setupCustomTabBar
{
    self.customTabBar = [[UIView alloc] init];
    self.customTabBar.backgroundColor = Color_White;
    self.customTabBar.layer.shadowColor = Color_Theme_131F27.CGColor;
    self.customTabBar.layer.shadowOffset = CGSizeMake(0, -2);
    self.customTabBar.layer.shadowOpacity = 0.1;
    self.customTabBar.layer.cornerRadius = 30.f;
    self.customTabBar.layer.masksToBounds = YES;
    [self.view addSubview:self.customTabBar];
    
    [self.customTabBar mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.view.mas_centerX);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
        make.height.offset(60);
        make.width.offset(240);
    }];
    
    self.robotBtn = [self createTabBarButtonWithImage:@"robot" selImage:@"robot_sel"];
    self.robotBtn.tag = 0;
    [self.robotBtn addTarget:self action:@selector(btnClicked:) forControlEvents:UIControlEventTouchUpInside];
    [self.customTabBar addSubview:self.robotBtn];
    [self.robotBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.bottom.equalTo(self.customTabBar);
        make.width.offset(120);
    }];
    self.robotBtn.backgroundColor = Color_Theme_131F27;
    
    self.meBtn = [self createTabBarButtonWithImage:@"me" selImage:@"me_sel"];
    self.meBtn.tag = 1;
    [self.meBtn addTarget:self action:@selector(btnClicked:) forControlEvents:UIControlEventTouchUpInside];
    [self.customTabBar addSubview:self.meBtn];
    [self.meBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.top.bottom.equalTo(self.customTabBar);
        make.width.offset(120);
    }];
    
    // 默认选中“设备”页面
    self.selectedIndex = 0;
}

#pragma mark - 创建 TabBar 按钮
- (UIButton *)createTabBarButtonWithImage:(NSString *)imageName selImage:(NSString *)selImageName
{
    UIButton *btn = [[UIButton alloc] init];
    [btn setImage:[UIImage imageNamed:imageName] forState:UIControlStateNormal];
    [btn setImage:[UIImage imageNamed:selImageName] forState:UIControlStateSelected];
    btn.layer.cornerRadius = 30.f;
    btn.layer.masksToBounds = YES;
    return btn;
}

#pragma mark - 按钮点击事件
- (void)btnClicked:(UIButton *)sender
{
    self.selectedIndex = sender.tag;
}

#pragma mark - 适配子控制器
- (void)setSelectedIndex:(NSUInteger)selectedIndex
{
    [super setSelectedIndex:selectedIndex];
    if (selectedIndex == 0) {
        self.robotBtn.backgroundColor = Color_Theme_131F27;
        self.meBtn.backgroundColor = Color_White;
        self.robotBtn.selected = YES;
        self.meBtn.selected = NO;
    } else {
        self.robotBtn.backgroundColor = Color_White;
        self.meBtn.backgroundColor = Color_Theme_131F27;
        self.robotBtn.selected = NO;
        self.meBtn.selected = YES;
    }
}

#pragma mark - Setters


#pragma mark - Getters


@end
