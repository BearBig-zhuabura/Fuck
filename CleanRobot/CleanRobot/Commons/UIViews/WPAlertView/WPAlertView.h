//
//  WPAlertView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/9.
//

#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, WPAlertButtonType) {
    WPAlertButtonTypePrimary,   // 深色按钮
    WPAlertButtonTypeSecondary, // 浅色按钮
    WPAlertButtonTypeSingle     // 单按钮
};

typedef void(^WPAlertButtonAction)(void);
typedef void(^WPAlertInputAction)(NSArray<NSString *> *inputContents);
typedef void (^WPAlertRatingAction)(NSInteger score);

@interface WPAlertView : UIView

/// 初始化 Alert（双按钮）- 创建后自动显示
+ (instancetype)alertWithTitle:(NSString *)title
                       message:(NSString *)message
            primaryButtonTitle:(NSString *)primaryTitle
          secondaryButtonTitle:(NSString *)secondaryTitle
               primaryAction:(WPAlertButtonAction)primaryAction
             secondaryAction:(WPAlertButtonAction)secondaryAction;

/// 初始化 Alert（单按钮）- 创建后自动显示
+ (instancetype)alertWithTitle:(NSString *)title
                       message:(NSString *)message
                  singleButtonTitle:(NSString *)singleTitle
                      singleAction:(WPAlertButtonAction)singleAction;

/// 初始化带输入框的 Alert（双按钮）
/// @param inputTitles 输入框上方的标题数组（如@[@"Old Password", @"New Password"]）
+ (instancetype)alertWithTitle:(NSString *)title
                       message:(NSString *)message
                   inputTitles:(NSArray<NSString *> *)inputTitles
            primaryButtonTitle:(NSString *)primaryTitle
            primaryInputAction:(WPAlertInputAction)primaryAction;

+ (instancetype)alertAppRatingWithTitle:(NSString *)title
                                message:(NSString *)message
                     primaryButtonTitle:(NSString *)primaryTitle
                   secondaryButtonTitle:(NSString *)secondaryTitle
                          primaryAction:(WPAlertRatingAction)primaryAction
                        secondaryAction:(WPAlertButtonAction)secondaryAction;

@end
