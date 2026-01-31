//
//  MBProgressHUD+JASON.h
//  Lhkh_Base
//
//  Created by Weapon on 2016/11/19.
//  Copyright © 2016 Lhkh. All rights reserved.
//

#import <MBProgressHUD/MBProgressHUD.h>

@interface MBProgressHUD (wp)

//显示图标与信息
+ (void)show:(NSString *)text icon:(NSString *)icon view:(UIView *)view;

+ (void)showSuccess:(NSString *)success toView:(UIView *)view;
+ (void)showWarning:(NSString *)warning toView:(UIView *)view;
+ (void)showError:(NSString *)error toView:(UIView *)view;

+ (void)showSuccess:(NSString *)succes;
+ (void)showWarning:(NSString *)warning;
+ (void)showError:(NSString *)error;


//只显示提示信息
+ (void)showTips:(NSString *)tips toView:(UIView *)view;
+ (void)showTips:(NSString *)tips;
+ (void)showTips:(NSString *)tips duration:(NSTimeInterval)duration;

//显示加载动画
+ (MBProgressHUD *)showHUDwithMessage:(NSString *)message toView:(UIView *)view;
+ (MBProgressHUD *)showHUDwithMessage:(NSString *)message;

+ (void)hideHUDForView:(UIView *)view;
+ (void)hideHUD;
+ (void)hideRequestHUD;

- (void)hide;

@end
