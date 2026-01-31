//
//  WPKeyWindowManager.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/11.
//

#import "WPKeyWindowManager.h"
#import "WPBaseNavigationController.h"
#import "WPTabBarController.h"
#import "CRAccountSureVC.h"
#import "CRLoginVC.h"

@interface WPKeyWindowManager ()

@end

static WPKeyWindowManager *instance = nil;

@implementation WPKeyWindowManager

+ (instancetype)sharedWindow
{
    return [[self alloc] init];
}

+ (id)allocWithZone:(struct _NSZone *)zone
{
    if(instance == nil){
        static dispatch_once_t onceToken;
        dispatch_once(&onceToken, ^{
            instance = [super allocWithZone:zone];
        });
    }
    return instance;
}

- (id)init
{
    if(instance == nil){
        static dispatch_once_t onceToken;
        dispatch_once(&onceToken, ^{
            instance = [super init];
        });
    }
    return instance;
}



#pragma public mothed
- (void)showKeyWindowRootVC:(UIWindow*)window
{
    self.keyWindow = window;
    self.keyWindow.backgroundColor = Color_White;
    [self showAccountSureView];
}

//账户确认界面
- (void)showAccountSureView
{
    CRAccountSureVC *accountSureVC = [[CRAccountSureVC alloc] init];
    WPBaseNavigationController *fNVC = [[WPBaseNavigationController alloc]init];
    [fNVC addChildViewController:accountSureVC];
    self.keyWindow.rootViewController = fNVC;
    [self.keyWindow makeKeyAndVisible];
}

//
- (void)showLoginView:(id)target
{
    CRLoginVC *loginVC = [[CRLoginVC alloc] init];
    WPBaseNavigationController *loginNVC = [[WPBaseNavigationController alloc]init];
    [loginNVC addChildViewController:loginVC];
    self.keyWindow.rootViewController = loginNVC;
    [self.keyWindow makeKeyAndVisible];
}

//带tabBar主页面
- (void)showTabBarView
{
    WPTabBarController *tabBarVC = [[WPTabBarController alloc] init];
    self.keyWindow.rootViewController = tabBarVC;
    [self.keyWindow makeKeyAndVisible];
}

//不带tabBar主页面
- (void)showNavigationView
{
//    WPMainVC *mainVC = [[WPMainVC alloc] init];
//    WPNavigationController *mainNVC = [[WPNavigationController alloc]init];
//    [mainNVC addChildViewController:mainVC];
//    self.keyWindow.rootViewController = mainNVC;
//    [self.keyWindow makeKeyAndVisible];
}

@end
