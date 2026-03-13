//
//  MBProgressHUD+wp.m
//
//  Created by Weapon on 2016/11/19.
//  Copyright © 2016 Lhkh. All rights reserved.
//

#import "MBProgressHUD+wp.h"

@implementation MBProgressHUD (wp)

static const MBProgressHUD *hud;

+ (void)show:(NSString *)text icon:(NSString *)icon view:(UIView *)view
{
    if (view == nil) {
        // 使用场景窗口或第一响应者
        UIWindow *keyWindow = nil;
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
                UIWindowScene *windowScene = (UIWindowScene *)scene;
                if (windowScene.windows.count > 0) {
                    keyWindow = windowScene.windows.firstObject;
                    break;
                }
            }
        }
        view = keyWindow;
    }
    
    // 快速显示一个提示信息
    MBProgressHUD *hud = [MBProgressHUD showHUDAddedTo:view animated:YES];
    
    hud.bezelView.style = MBProgressHUDBackgroundStyleSolidColor;
    if (WPStrIsNotEmpty(icon)) {
        hud.mode = MBProgressHUDModeCustomView;
        
        if ([icon containsString:@"success"]) {
            hud.bezelView.color = [[UIColor greenColor] colorWithAlphaComponent:0.8];
        }else if([icon containsString:@"warning"]){
            hud.bezelView.color = [[UIColor orangeColor] colorWithAlphaComponent:0.8];
        }else if([icon containsString:@"error"]){
            hud.bezelView.color = [[UIColor redColor] colorWithAlphaComponent:0.8];
        }else{
            hud.bezelView.color = [[UIColor blackColor] colorWithAlphaComponent:0.8];
        }
        UIView *customView = [[UIView alloc] initWithFrame:CGRectZero];
        customView.backgroundColor = Color_Clear;
        
        UIImageView *iconImgv = [[UIImageView alloc] initWithImage:[UIImage imageNamed:[NSString stringWithFormat:@"MBProgressHUD.bundle/%@", icon]]];
        [customView addSubview:iconImgv];
        
        UILabel *msgLabel = [[UILabel alloc] init];
        msgLabel.text = text;
        msgLabel.textColor = [UIColor whiteColor];
        msgLabel.font = PoppinsFontMedium(FontSize14);
        msgLabel.numberOfLines = 0;
        [customView addSubview:msgLabel];
        
        customView.frame = hud.bezelView.frame;
        
        
        
        [iconImgv mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(customView);
            make.left.equalTo(customView);
            make.width.height.offset(24);
        }];
        
        [msgLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(iconImgv.mas_right).offset(5);
            make.right.equalTo(customView);
            make.top.bottom.equalTo(customView);
            make.centerY.equalTo(customView);
        }];
        
        hud.customView = customView;
        
//        hud.customView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:[NSString stringWithFormat:@"MBProgressHUD.bundle/%@", icon]]];
        
    }else{
        hud.label.text = text;
        hud.label.font = PoppinsFontMedium(FontSize14);
        hud.label.numberOfLines = 0;
        hud.contentColor = [UIColor whiteColor];
        hud.margin = 15;
        hud.bezelView.color = [[UIColor blackColor] colorWithAlphaComponent:0.8];
        hud.mode = MBProgressHUDModeText;
    }
    
    hud.bezelView.layer.cornerRadius = 20.f;
    hud.animationType = MBProgressHUDAnimationZoom;
    hud.removeFromSuperViewOnHide = YES;
    hud.userInteractionEnabled = NO;
    
    [hud hideAnimated:YES afterDelay:3];
}


+ (void)showSuccess:(NSString *)success toView:(UIView *)view
{
    [self show:success icon:@"success.png" view:view];
}

+ (void)showWarning:(NSString *)warning toView:(UIView *)view
{
    [self show:warning icon:@"warning.png" view:view];
}

+ (void)showError:(NSString *)error toView:(UIView *)view
{
    [self show:error icon:@"error.png" view:view];
}

+ (void)showSuccess:(NSString *)succes
{
    [self showSuccess:succes toView:nil];
}

+ (void)showWarning:(NSString *)warning
{
    [self showWarning:warning toView:nil];
}

+ (void)showError:(NSString *)error
{
    [self showError:error toView:nil];
}

+ (void)showTips:(NSString *)tips toView:(UIView *)view
{
    [self show:tips icon:nil view:view];
    
    CGFloat offsetY = -(Screen_H*0.5 - 300);
    [hud setOffset:CGPointMake(0.f, offsetY)];
}

+ (void)showTips:(NSString *)tips
{
    [self showTips:tips toView:nil];
}

+ (void)showTips:(NSString *)tips duration:(NSTimeInterval)duration
{
    if (tips == nil) return;
    
    // 使用场景窗口或第一响应者
    UIWindow *keyWindow = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            if (windowScene.windows.count > 0) {
                keyWindow = windowScene.windows.firstObject;
                break;
            }
        }
    }
    
    if (keyWindow == nil) return;
    
    // 快速显示一个提示信息
    MBProgressHUD *hud = [MBProgressHUD showHUDAddedTo:keyWindow animated:YES];
    
    // 配置HUD样式
    hud.bezelView.style = MBProgressHUDBackgroundStyleSolidColor;
    hud.label.text = tips;
    hud.label.font = PoppinsFontMedium(FontSize14);
    hud.contentColor = [UIColor whiteColor];
    hud.margin = 15;
    hud.bezelView.color = [[UIColor blackColor] colorWithAlphaComponent:0.8];
    hud.mode = MBProgressHUDModeText;
    hud.bezelView.layer.cornerRadius = 20.f;
    hud.animationType = MBProgressHUDAnimationZoom;
    hud.removeFromSuperViewOnHide = YES;
    hud.userInteractionEnabled = NO;
    
    // 使用自定义时长
    [hud hideAnimated:YES afterDelay:duration];
}

+ (MBProgressHUD *)showHUDwithMessage:(NSString *)message toView:(UIView *)view
{
    if (view == nil) {
        // 使用场景窗口或第一响应者
        UIWindow *keyWindow = nil;
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
                UIWindowScene *windowScene = (UIWindowScene *)scene;
                if (windowScene.windows.count > 0) {
                    keyWindow = windowScene.windows.firstObject;
                    break;
                }
            }
        }
        view = keyWindow;
    }
    
    // 快速显示一个提示信息
    MBProgressHUD *hud = [MBProgressHUD showHUDAddedTo:view animated:YES];
    // 隐藏时候从父控件中移除
    hud.removeFromSuperViewOnHide = YES;
    hud.label.text = message;
    hud.label.font = PoppinsFontMedium(FontSize14);
    hud.contentColor = [UIColor whiteColor];
    hud.bezelView.style = MBProgressHUDBackgroundStyleSolidColor;
    hud.bezelView.color = [[UIColor blackColor] colorWithAlphaComponent:0.8];
    hud.userInteractionEnabled = YES;
    return hud;
}

+ (MBProgressHUD *)showHUDwithMessage:(NSString *)message
{
    return [self showHUDwithMessage:message toView:nil];
}

+ (void)hideHUDForView:(UIView *)view
{
    if (view == nil) {
        // 使用场景窗口或第一响应者
        UIWindow *keyWindow = nil;
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
                UIWindowScene *windowScene = (UIWindowScene *)scene;
                if (windowScene.windows.count > 0) {
                    keyWindow = windowScene.windows.firstObject;
                    break;
                }
            }
        }
        view = keyWindow;
    }
    [MBProgressHUD hideHUDForView:view animated:YES];
}

+ (void)hideHUD
{
    [self hideHUDForView:nil];
}

+ (void)hideRequestHUD
{
    [self hideHUDForView:nil];
    // 添加双重保险，确保所有window上的HUD都被隐藏
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            for (UIWindow *window in windowScene.windows) {
                [MBProgressHUD hideHUDForView:window animated:YES];
            }
        }
    }
}

- (void)hide
{
    [self hideAnimated:YES];
}

@end
