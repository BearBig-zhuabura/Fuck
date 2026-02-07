//
//  UILabel+wp.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/15.
//

#import "UILabel+wp.h"
#import <objc/runtime.h>
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>

@implementation WPAttributeModel

@end

@implementation UILabel (wp)

#pragma mark - 改变行间距和文字间距

+ (void)changeLineSpaceForLabel:(UILabel *)label WithSpace:(float)space
{
    NSString *labelText = label.text;
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:labelText];
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    [paragraphStyle setLineSpacing:space];
    [attributedString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [labelText length])];
    label.attributedText = attributedString;
    [label sizeToFit];
    
}

+ (void)changeWordSpaceForLabel:(UILabel *)label WithSpace:(float)space
{
    NSString *labelText = label.text;
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:labelText attributes:@{NSKernAttributeName:@(space)}];
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    [attributedString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [labelText length])];
    label.attributedText = attributedString;
    [label sizeToFit];
    
}

+ (void)changeSpaceForLabel:(UILabel *)label withLineSpace:(float)lineSpace WordSpace:(float)wordSpace
{
    NSString *labelText = label.text;
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:labelText attributes:@{NSKernAttributeName:@(wordSpace)}];
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    [paragraphStyle setLineSpacing:lineSpace];
    [attributedString addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, [labelText length])];
    label.attributedText = attributedString;
    [label sizeToFit];
    
}



#pragma mark - 可点击具体文字
#pragma mark - 关联对象Key
static const void *WPClickableTextsKey = &WPClickableTextsKey;
static const void *WPClickBlockKey = &WPClickBlockKey;
static const void *WPClickTextColorKey = &WPClickTextColorKey;
static const void *WPClickTextFontKey = &WPClickTextFontKey;
static const void *WPClickTextUnderlineKey = &WPClickTextUnderlineKey;
#pragma mark - AssociatedObjects
#pragma mark - 关联对象Setter/Getter
- (void)setWp_clickableTexts:(NSArray<NSString *> *)wp_clickableTexts
{
    objc_setAssociatedObject(self, WPClickableTextsKey, wp_clickableTexts, OBJC_ASSOCIATION_COPY_NONATOMIC);
}

- (NSArray<NSString *> *)wp_clickableTexts
{
    return objc_getAssociatedObject(self, WPClickableTextsKey);
}

- (void)setWp_clickBlock:(WPTapableTextClickBlock)wp_clickBlock
{
    objc_setAssociatedObject(self, WPClickBlockKey, wp_clickBlock, OBJC_ASSOCIATION_COPY_NONATOMIC);
}

- (WPTapableTextClickBlock)wp_clickBlock
{
    return objc_getAssociatedObject(self, WPClickBlockKey);
}

- (void)setWp_clickTextColor:(UIColor *)wp_clickTextColor
{
    objc_setAssociatedObject(self, WPClickTextColorKey, wp_clickTextColor, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (UIColor *)wp_clickTextColor
{
    return objc_getAssociatedObject(self, WPClickTextColorKey) ?: Color_Theme_131F27;
}

- (void)setWp_clickTextFont:(UIFont *)wp_clickTextFont
{
    objc_setAssociatedObject(self, WPClickTextFontKey, wp_clickTextFont, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (UIFont *)wp_clickTextFont
{
    return objc_getAssociatedObject(self, WPClickTextFontKey) ?: PoppinsFontRegular(FontSize16);
}

- (void)setWp_clickTextIsUnderline:(BOOL)wp_clickTextIsUnderline
{
    objc_setAssociatedObject(self, WPClickTextUnderlineKey, @(wp_clickTextIsUnderline), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (BOOL)wp_clickTextIsUnderline
{
    NSNumber *num = objc_getAssociatedObject(self, WPClickTextUnderlineKey);
    return num ? num.boolValue : YES;
}

#pragma mark - 公开方法
- (void)wp_addClickableTexts:(NSArray<NSString *> *)clickTexts clickBlock:(WPTapableTextClickBlock)clickBlock
{
    if (!clickTexts || clickTexts.count == 0 || !self.text) return;
    
    // 1. 保存可点击文字和回调
    self.wp_clickableTexts = clickTexts;
    self.wp_clickBlock = clickBlock;
    
    // 2. 设置富文本样式（标记可点击文字）
    [self setupClickableTextStyle];
    
    // 3. 添加点击手势（确保Label可交互）
    self.userInteractionEnabled = YES;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(wp_handleTextTap:)];
    [self addGestureRecognizer:tap];
}

- (void)wp_setClickableTextStyleWithColor:(UIColor *)color font:(nullable UIFont *)font isUnderline:(BOOL)isUnderline
{
    self.wp_clickTextColor = color;
    self.wp_clickTextFont = font;
    self.wp_clickTextIsUnderline = isUnderline;
    
    // 重新设置样式
    [self setupClickableTextStyle];
}

#pragma mark - 私有方法
/// 设置可点击文字的富文本样式
- (void)setupClickableTextStyle
{
    NSMutableAttributedString *attrStr = [[NSMutableAttributedString alloc] initWithString:self.text];
    
    // 遍历可点击文字，设置样式
    for (NSString *clickText in self.wp_clickableTexts) {
        NSRange range = [self.text rangeOfString:clickText];
        if (range.location == NSNotFound) continue;
        
        // 设置颜色
        [attrStr addAttribute:NSForegroundColorAttributeName value:self.wp_clickTextColor range:range];
        // 设置字体
        [attrStr addAttribute:NSFontAttributeName value:self.wp_clickTextFont range:range];
        // 设置下划线
        if (self.wp_clickTextIsUnderline) {
            [attrStr addAttribute:NSUnderlineStyleAttributeName value:@(NSUnderlineStyleSingle) range:range];
        }
    }
    
    self.attributedText = attrStr;
}

/// 处理文字点击事件
- (void)wp_handleTextTap:(UITapGestureRecognizer *)tap
{
    if (!self.wp_clickBlock || !self.attributedText) return;
    
    // 1. 获取点击位置的坐标（转换为Label内的坐标）
    CGPoint tapPoint = [tap locationInView:self];
    
    // 2. 获取Label的文字布局管理器
    NSTextStorage *textStorage = [[NSTextStorage alloc] initWithAttributedString:self.attributedText];
    NSLayoutManager *layoutManager = [[NSLayoutManager alloc] init];
    [textStorage addLayoutManager:layoutManager];
    
    NSTextContainer *textContainer = [[NSTextContainer alloc] initWithSize:self.bounds.size];
    textContainer.lineFragmentPadding = 0; // 去除默认内边距
    textContainer.maximumNumberOfLines = self.numberOfLines;
    textContainer.lineBreakMode = self.lineBreakMode;
    [layoutManager addTextContainer:textContainer];
    
    // 3. 计算点击位置对应的文字索引
    NSInteger characterIndex = [layoutManager characterIndexForPoint:tapPoint
                                                      inTextContainer:textContainer
                             fractionOfDistanceBetweenInsertionPoints:NULL];
    
    // 4. 校验索引范围，判断点击的是哪个可点击文字
    if (characterIndex < 0 || characterIndex >= self.text.length) return;
    
    for (NSString *clickText in self.wp_clickableTexts) {
        NSRange range = [self.text rangeOfString:clickText];
        if (NSLocationInRange(characterIndex, range)) {
            // 触发回调
            self.wp_clickBlock(self, clickText, range);
            break;
        }
    }
}

@end
