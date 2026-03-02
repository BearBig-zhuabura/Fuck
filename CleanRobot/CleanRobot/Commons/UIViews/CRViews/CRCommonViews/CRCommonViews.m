//
//  CRViews.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/16.
//

#import "CRCommonViews.h"

@implementation CRCommonViews

+ (UIView*)createCircleViewWithBgColor:(UIColor*)bgColor radius:(CGFloat)radius
{
    UIView *view = [[UIView alloc] initWithFrame:CGRectZero];
    view.backgroundColor = bgColor;
    view.layer.cornerRadius = radius;
    view.layer.masksToBounds = YES;
    return view;
}

+ (UILabel*)createTitleLabelWithText:(NSString *)text textColor:(UIColor *)textColor textFont:(UIFont *)textFont
{
    UILabel *label = [[UILabel alloc] init];
    label.numberOfLines = 0;
    NSMutableAttributedString *attrStr = [[NSMutableAttributedString alloc] initWithString:text];
    [attrStr addAttribute:NSFontAttributeName value:textFont range:NSMakeRange(0, attrStr.length)];
    [attrStr addAttribute:NSForegroundColorAttributeName value:textColor range:NSMakeRange(0, attrStr.length)];
    label.attributedText = attrStr;
    return label;
}

+ (UILabel*)createDescLabelWithText:(NSString *)text textColor:(UIColor *)textColor textFont:(UIFont *)textFont
{
    UILabel *label = [[UILabel alloc] init];
    label.numberOfLines = 0;
    NSMutableAttributedString *attrStr = [[NSMutableAttributedString alloc] initWithString:text];
    [attrStr addAttribute:NSFontAttributeName value:textFont range:NSMakeRange(0, attrStr.length)];
    [attrStr addAttribute:NSForegroundColorAttributeName value:textColor range:NSMakeRange(0, attrStr.length)];
    label.attributedText = attrStr;
    return label;
}

+ (UILabel*)createDescLabelWithText:(NSString *)text textColor:(UIColor *)textColor textFont:(UIFont *)textFont specialText:(NSString*)specialText specialTextColor:(UIColor*)specialTextColor specialTextFont:(UIFont *)specialTextFont
{
    UILabel *label = [[UILabel alloc] init];
    label.numberOfLines = 0;
    NSMutableAttributedString *attrStr = [[NSMutableAttributedString alloc] initWithString:text];
    [attrStr addAttribute:NSFontAttributeName value:textFont range:NSMakeRange(0, attrStr.length)];
    [attrStr addAttribute:NSForegroundColorAttributeName value:textColor range:NSMakeRange(0, attrStr.length)];
    [attrStr addAttribute:NSFontAttributeName value:specialTextFont range:[attrStr.string rangeOfString:specialText]];
    [attrStr addAttribute:NSForegroundColorAttributeName value:specialTextColor range:[attrStr.string rangeOfString:specialText]];
    [attrStr addAttribute:NSUnderlineStyleAttributeName value:@(NSUnderlineStyleSingle) range:[attrStr.string rangeOfString:specialText]];
    label.attributedText = attrStr;
    return label;
}

+ (UIButton*)createOpButtonWithTitle:(NSString *)title titleColor:(UIColor*)titleColor titleFont:(UIFont*)titleFont bgColor:(UIColor*)bgColor radius:(CGFloat)radius borderWidth:(CGFloat)borderWidth borderColor:(UIColor*)borderColor

{
    UIButton *btn = [[UIButton alloc] initWithFrame:CGRectZero];
    [btn setTitle:title forState:UIControlStateNormal];
    [btn setTitleColor:titleColor forState:UIControlStateNormal];
    btn.titleLabel.font = titleFont;
    btn.layer.cornerRadius = radius;
    btn.layer.masksToBounds = radius!=0? YES:NO;
    if (borderWidth != 0) {
        btn.layer.borderWidth = borderWidth;
        btn.layer.borderColor = borderColor.CGColor;
    }
    btn.backgroundColor = bgColor;
    return btn;
}

//忘记密码
+ (UIButton*)createForgetPwdBtn
{
    UIButton *btn = [[UIButton alloc] initWithFrame:CGRectZero];
    NSString *text = [[WPLanguageUtil sharedManager] localizedStringForKey:@"forgetPassword"];
    NSMutableAttributedString *attrStr = [[NSMutableAttributedString alloc] initWithString:text];
    [attrStr addAttribute:NSFontAttributeName
                         value:PoppinsFontSemiBold(FontSize12)
                         range:[attrStr.string rangeOfString:text]];
    [attrStr addAttribute:NSForegroundColorAttributeName value:Color_Theme_131F27 range:[attrStr.string rangeOfString:text]];
    [attrStr addAttribute:NSUnderlineStyleAttributeName value:@(NSUnderlineStyleSingle) range:[attrStr.string rangeOfString:text]];
    [btn setAttributedTitle:attrStr forState:UIControlStateNormal];
    return btn;
}

//创建一个label
+ (UILabel*)createCanTapLabelWithText:(NSString *)text textColor:(UIColor*)textColor textFont:(UIFont*)textFont
{
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectZero];
    label.text = text;
    label.textColor = textColor;
    label.textAlignment = NSTextAlignmentCenter;
    label.font = textFont;
    return label;
}

+ (UIButton*)createCircleBtnWithIcon:(NSString*)icon bgColor:(UIColor*)bgColor radius:(CGFloat)radius
{
    UIButton *btn = [[UIButton alloc] initWithFrame:CGRectZero];
    [btn setImage:Image(icon) forState:UIControlStateNormal];
    [btn setBackgroundColor:bgColor];
    btn.layer.cornerRadius = radius;
    btn.layer.masksToBounds = YES;
    return btn;
}

+ (UIButton*)createBtnWithIcon:(NSString*)icon selectIcon:(NSString*)selectIcon
{
    UIButton *btn = [[UIButton alloc] initWithFrame:CGRectZero];
    [btn setImage:Image(icon) forState:UIControlStateNormal];
    [btn setImage:Image(selectIcon) forState:UIControlStateSelected];
    return btn;
}

+ (UIView*)createLineViewWithBgColor:(UIColor*)bgColor
{
    UIView *view = [[UIView alloc] initWithFrame:CGRectZero];
    view.backgroundColor = bgColor;
    return view;
}

+ (UILabel*)createLabelWithVal1:(NSString *)val1 val2:(NSString *)val2 val1Unit:(NSString *)valUnit1 val2Unit:(NSString *)valUnit2 textColor:(UIColor *)textColor unitColor:(UIColor *)unitColor textFont:(UIFont *)textFont unitFont:(UIFont *)unitFont
{
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectZero];
    NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] init];
        
    [attributedText appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@", val1]
                                                                           attributes:@{NSFontAttributeName: textFont,                          NSForegroundColorAttributeName: textColor}]];
    [attributedText appendAttributedString:[[NSAttributedString alloc] initWithString:valUnit1
                                                                           attributes:@{NSFontAttributeName: unitFont,
                                                                                        NSForegroundColorAttributeName: unitColor}]];
    
    [attributedText appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@", val2]
                                                                           attributes:@{NSFontAttributeName: textFont,
                                                                                        NSForegroundColorAttributeName: textColor}]];
    [attributedText appendAttributedString:[[NSAttributedString alloc] initWithString:valUnit2
                                                                           attributes:@{NSFontAttributeName: unitFont,
                                                                                        NSForegroundColorAttributeName: unitColor}]];
    label.attributedText = attributedText;
    return label;
}

+ (UILabel*)createLabelWithVal:(NSString *)val valUnit:(NSString *)valUnit textColor:(UIColor *)textColor unitColor:(UIColor *)unitColor textFont:(UIFont *)textFont unitFont:(UIFont *)unitFont
{
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectZero];
    NSMutableAttributedString *attributedText = [[NSMutableAttributedString alloc] init];
        
        [attributedText appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@", val]
                                                                               attributes:@{NSFontAttributeName: textFont,                          NSForegroundColorAttributeName: textColor}]];
        [attributedText appendAttributedString:[[NSAttributedString alloc] initWithString:valUnit
                                                                               attributes:@{NSFontAttributeName: unitFont,
                                                                                            NSForegroundColorAttributeName: unitColor}]];
        
    label.attributedText = attributedText;
    return label;
}

@end
