//
//  WPKeyWindowManager.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/11.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface WPKeyWindowManager : NSObject
@property (nonatomic, strong) UIWindow *keyWindow;
+ (instancetype)sharedWindow;
- (void)showKeyWindowRootVC:(UIWindow*)keyWindow;
//展示账户确认页面
- (void)showAccountSureView;
//展示登录界面
- (void)showLoginView:(id)target;
//展示业务界面
- (void)showTabBarView;

@end

NS_ASSUME_NONNULL_END
