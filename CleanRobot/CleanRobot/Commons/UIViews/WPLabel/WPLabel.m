//
//  WPLabel.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/12.
//

#import "WPLabel.h"

@interface WPLabel()

@end

@implementation WPLabel

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame
{
    if (self = [super initWithFrame:frame]) {
        [self layoutCustomViews];
    }
    return self;
}


#pragma mark - Layout SubViews
/// 初始化默认配置
- (void)layoutCustomViews
{
    self.padding = UIEdgeInsetsMake(8, 12, 8, 12); // 默认上下8，左右12的内边距
    self.cornerRadius = 10; // 默认圆角8
    self.borderWidth = 1.0; // 默认边框宽度1
    self.borderColor = [UIColor lightGrayColor]; // 默认边框浅灰色
    self.textAlignment = NSTextAlignmentCenter; // 默认文字居中
}
/// 适配AutoLayout，尺寸变化时重新布局
- (void)layoutSubviews {
    [super layoutSubviews];
    [self setupCornerAndBorder];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configView
{
    
}

#pragma mark - Private Methods
/// 重写绘制文本的区域（核心：实现padding）
- (CGRect)textRectForBounds:(CGRect)bounds limitedToNumberOfLines:(NSInteger)numberOfLines
{
    // 调整文本绘制区域，加上padding
    CGRect textRect = [super textRectForBounds:UIEdgeInsetsInsetRect(bounds, self.padding)
                         limitedToNumberOfLines:numberOfLines];
    // 反向调整，保证label的整体尺寸适配padding
    textRect.origin.x -= self.padding.left;
    textRect.origin.y -= self.padding.top;
    textRect.size.width += (self.padding.left + self.padding.right);
    textRect.size.height += (self.padding.top + self.padding.bottom);
    return textRect;
}

/// 重写绘制文本方法，应用padding
- (void)drawTextInRect:(CGRect)rect
{
    [super drawTextInRect:UIEdgeInsetsInsetRect(rect, self.padding)];
    // 设置圆角和边框（放在这里保证布局更新后也能生效）
    [self setupCornerAndBorder];
}

/// 统一设置圆角和边框
- (void)setupCornerAndBorder
{
    self.layer.cornerRadius = self.cornerRadius;
    self.layer.borderWidth = self.borderWidth;
    self.layer.borderColor = self.borderColor.CGColor;
    self.layer.masksToBounds = YES;
    self.layer.shouldRasterize = YES;
    self.layer.rasterizationScale = [UIScreen mainScreen].scale;
}

#pragma mark - Setters


#pragma mark - Getters



@end
