//
//  WPNavigationViewController.m
//  Weapon
//
//  Created by weaponChen on 2026/1/12.
//

#import "WPBaseNavigationController.h"
#import "WPBaseViewController.h"

// 全局静态变量存储返回按钮样式
static UIImage *_globalBackBtnImage;
static NSString *_globalBackBtnTitle;
static UIColor *_globalBackBtnTitleColor;

@interface WPBaseNavigationController ()<UIGestureRecognizerDelegate, UINavigationControllerDelegate>

/// 侧滑返回手势（保存引用方便子类管理）
@property (nonatomic, assign) UIGestureRecognizer *popGesture;

@end

@implementation WPBaseNavigationController

+ (void)setupGlobalNavigationBarStyle
{
    // 全局导航栏样式配置（可根据项目需求修改）
    UINavigationBar *navBar = [UINavigationBar appearance];
    
    // 背景色
    navBar.barTintColor = Color_White;
    // 标题样式
    navBar.titleTextAttributes = @{NSFontAttributeName: PoppinsFontMedium(18),
                                   NSForegroundColorAttributeName: Color_Theme_131F27};
    // 按钮样式
    UIBarButtonItem *barItem = [UIBarButtonItem appearance];
    barItem.tintColor = Color_Theme_131F27;
    // 隐藏底部阴影线
    navBar.shadowImage = [UIImage new];
    [navBar setBackgroundImage:[UIImage new] forBarMetrics:UIBarMetricsDefault];
}


- (void)viewDidLoad
{
    [super viewDidLoad];
    // 初始化侧滑手势（复用系统手势，保证体验一致）
    self.popGesture = self.interactivePopGestureRecognizer;
    self.popGesture.delegate = self;
    // 设置导航控制器代理，用于监听视图控制器显示完成事件
    self.delegate = self;
}

#pragma mark pushViewController
-(void)pushViewController:(UIViewController *)viewController animated:(BOOL)animated
{
    if (self.childViewControllers.count > 0) {
        viewController.hidesBottomBarWhenPushed = YES;
        //自定义导航栏返回按钮
        UIView *view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 40, 40)];
        view.backgroundColor = [UIColor clearColor];
        UIImageView *imageView = [[UIImageView alloc] initWithImage:Image(@"back")];
        imageView.center = view.center;
        [view addSubview:imageView];
        UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
        [button setFrame:CGRectMake(0, 0, view.frame.size.width, view.frame.size.height)];
        [button addTarget:self action:@selector(didTapBackButton) forControlEvents:UIControlEventTouchUpInside];
        [view addSubview:button];
        viewController.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:view];
    }else{
        
    }
    [super pushViewController:viewController animated:YES];
    [self setNavigationBarHidden:NO animated:YES];
    
    if ([self.navDelegate respondsToSelector:@selector(navigationControllerDidPush:)]) {
        [self.navDelegate navigationControllerDidPush:self];
    }
}

// 新增：重写pop方法，触发pop代理
- (nullable UIViewController *)popViewControllerAnimated:(BOOL)animated
{
    UIViewController *vc = [super popViewControllerAnimated:animated];
    if ([self.navDelegate respondsToSelector:@selector(navigationControllerDidPop:)]) {
        [self.navDelegate navigationControllerDidPop:self];
    }
    return vc;
}

//点击导航栏返回
- (void)didTapBackButton
{
    [self popViewControllerAnimated:YES];
    if ([self.navDelegate respondsToSelector:@selector(navigationControllerDidPop:)]) {
        [self.navDelegate navigationControllerDidPop:self];
    }
}

#pragma mark - 导航栏样式更新
- (void)updateNavigationBarStyleWithCurrentVC:(WPBaseViewController *)vc
{
    if (!vc) return;
    
    UINavigationBar *navBar = self.navigationBar;
    
    // 1. 优先使用页面自定义样式，无则用全局样式
    if (vc.navBarBgColor) {
        navBar.barTintColor = vc.navBarBgColor;
    } else {
        navBar.barTintColor = [UINavigationBar appearance].barTintColor;
    }
    
    if (vc.navBarTitleColor) {
        navBar.titleTextAttributes = @{NSForegroundColorAttributeName: vc.navBarTitleColor,
                                       NSFontAttributeName: vc.navBarTitleFont ?: PoppinsFontMedium(FontSize18)};
    } else {
        navBar.titleTextAttributes = [UINavigationBar appearance].titleTextAttributes;
    }
    
    if (vc.navBarTintColor) {
        navBar.tintColor = vc.navBarTintColor;
    } else {
        navBar.tintColor = [UINavigationBar appearance].tintColor;
    }
    
    // 2. 导航栏隐藏/显示
    navBar.hidden = vc.isNavBarHidden;
    
    // 3. 侧滑手势开关
    self.popGesture.enabled = vc.isPopGestureEnabled;
}

#pragma mark - UIGestureRecognizerDelegate
// 解决侧滑手势在根控制器时的冲突问题
- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)gestureRecognizer
{
    return self.viewControllers.count > 1;
}

#pragma mark - UINavigationControllerDelegate
// 视图控制器显示完成后调用，用于准确判断TabBar显示/隐藏时机
- (void)navigationController:(UINavigationController *)navigationController didShowViewController:(UIViewController *)viewController animated:(BOOL)animated
{
    // 调用自定义代理方法，通知TabBarController更新TabBar显示状态
    if ([self.navDelegate respondsToSelector:@selector(navigationControllerDidShowViewController:)]) {
        [self.navDelegate navigationControllerDidShowViewController:self];
    }
}

@end
