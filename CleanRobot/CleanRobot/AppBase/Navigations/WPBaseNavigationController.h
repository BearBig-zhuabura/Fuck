//
//  WPNavigationViewController.h
//  Weapon
//
//  Created by weaponChen on 2026/1/12.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class WPBaseViewController, WPBaseNavigationController;

@protocol WPBaseNavigationControllerDelegate <NSObject>
/// 导航控制器push了子页面
- (void)navigationControllerDidPush:(WPBaseNavigationController *)nav;
/// 导航控制器pop了页面（返回）
- (void)navigationControllerDidPop:(WPBaseNavigationController *)nav;
/// 导航控制器显示了视图控制器（用于准确判断TabBar显示/隐藏时机）
- (void)navigationControllerDidShowViewController:(WPBaseNavigationController *)nav;
@end

@interface WPBaseNavigationController : UINavigationController
@property (nonatomic, weak) id<WPBaseNavigationControllerDelegate> navDelegate;
+ (void)setupGlobalNavigationBarStyle;
- (void)updateNavigationBarStyleWithCurrentVC:(WPBaseViewController *)vc;
@end

NS_ASSUME_NONNULL_END
