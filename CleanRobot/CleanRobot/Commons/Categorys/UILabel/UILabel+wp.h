//
//  UILabel+wp.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/15.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UILabel (wp)
/**
 *  改变行间距
 */
+ (void)changeLineSpaceForLabel:(UILabel *)label WithSpace:(float)space;

/**
 *  改变字间距
 */
+ (void)changeWordSpaceForLabel:(UILabel *)label WithSpace:(float)space;

/**
 *  改变行间距和字间距
 */
+ (void)changeSpaceForLabel:(UILabel *)label withLineSpace:(float)lineSpace WordSpace:(float)wordSpace;


/// 可点击文字的回调Block
/// @param label 当前Label
/// @param tapText 被点击的文字内容
/// @param range 被点击文字的范围
typedef void(^WPTapableTextClickBlock)(UILabel *label, NSString *tapText, NSRange range);

/// 添加可点击的文字片段
/// @param clickTexts 可点击的文字数组（如@[@"Privacy Policy", @"User Agreement"]）
/// @param clickBlock 点击回调
- (void)wp_addClickableTexts:(NSArray<NSString *> *)clickTexts clickBlock:(WPTapableTextClickBlock)clickBlock;

/// 自定义可点击文字的样式（可选，默认蓝色+下划线）
/// @param color 文字颜色
/// @param font 文字字体
/// @param isUnderline 是否显示下划线
- (void)wp_setClickableTextStyleWithColor:(UIColor *)color font:(nullable UIFont *)font isUnderline:(BOOL)isUnderline;
@end

@interface WPAttributeModel : NSObject

@property (nonatomic, copy) NSString *str;
@property (nonatomic, assign) NSRange range;

@end

NS_ASSUME_NONNULL_END
