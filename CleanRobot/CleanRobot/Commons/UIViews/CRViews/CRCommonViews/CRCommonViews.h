//
//  CRViews.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CRCommonViews : NSObject

///创建圆形view
+ (UIView*)createCircleViewWithBgColor:(UIColor*)bgColor radius:(CGFloat)radius;

///创建一个标题label
+ (UILabel*)createTitleLabelWithText:(NSString*)text textColor:(UIColor*)textColor textFont:(UIFont*)textFont;

///创建一个说明label
+ (UILabel*)createDescLabelWithText:(NSString*)text textColor:(UIColor*)textColor textFont:(UIFont*)textFont;

///创建一个说明label， 并且对其中一个特殊内容着重展示
+ (UILabel*)createDescLabelWithText:(NSString *)text textColor:(UIColor *)textColor textFont:(UIFont *)textFont specialText:(NSString*)specialText specialTextColor:(UIColor*)specialTextColor specialTextFont:(UIFont *)specialTextFont;

///创建一个操作按钮
+ (UIButton*)createOpButtonWithTitle:(NSString *)title titleColor:(UIColor*)titleColor titleFont:(UIFont*)titleFont bgColor:(UIColor*)bgColor radius:(CGFloat)radius borderWidth:(CGFloat)borderWidth borderColor:(UIColor*)borderColor;

///创建忘记密码
+ (UIButton*)createForgetPwdBtn;

///创建可点击部分文字的label
+ (UILabel*)createCanTapLabelWithText:(NSString *)text textColor:(UIColor*)textColor textFont:(UIFont*)textFont;

///创建一个带icon的圆形按钮
+ (UIButton*)createCircleBtnWithIcon:(NSString*)icon bgColor:(UIColor*)bgColor radius:(CGFloat)radius;

///创建一个带icon的按钮
+ (UIButton*)createBtnWithIcon:(NSString*)icon selectIcon:(NSString*)selectIcon;

///创建线view
+ (UIView*)createLineViewWithBgColor:(UIColor*)bgColor;


///创建一个 80h39mins label
+ (UILabel*)createLabelWithVal1:(NSString*)val1 val2:(NSString*)val2
                            val1Unit:(NSString*)valUnit1
                           val2Unit:(NSString*)valUnit2
                          textColor:(UIColor*)textColor unitColor:(UIColor*)unitColor textFont:(UIFont*)textFont unitFont:(UIFont*)unitFont;

///创建一个 400 kft² label
+ (UILabel*)createLabelWithVal:(NSString*)val valUnit:(NSString*)valUnit textColor:(UIColor*)textColor unitColor:(UIColor*)unitColor textFont:(UIFont*)textFont unitFont:(UIFont*)unitFont;


@end

NS_ASSUME_NONNULL_END
