//
//  UIView+wp.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import "UIView+wp.h"

@implementation UIView (wp)
- (void)setSize:(CGSize)size
{
    CGRect frame = self.frame;
    frame.size = size;
    self.frame = frame;
}

- (void)setWidth:(CGFloat)width
{
    CGRect frame = self.frame;
    frame.size.width = width;
    self.frame = frame;
}

- (void)setHeight:(CGFloat)height
{
    CGRect frame = self.frame;
    frame.size.height = height;
    self.frame = frame;
}

- (void)setX:(CGFloat)x
{
    CGRect frame = self.frame;
    frame.origin.x = x;
    self.frame = frame;
}

- (void)setY:(CGFloat)y
{
    CGRect frame = self.frame;
    frame.origin.y = y;
    self.frame = frame;
}


- (void)setCenterX:(CGFloat)centerX
{
    CGPoint center = self.center;
    center.x = centerX;
    self.center = center;
}

- (void)setCenterY:(CGFloat)centerY
{
    CGPoint center = self.center;
    center.y = centerY;
    self.center = center;
}

- (void)setBottom:(CGFloat)bottom
{
    
}

-(void)setOrigin:(CGPoint)origin
{
    CGRect frame=self.frame;
    frame.origin=origin;
    self.frame=frame;
}

- (void)setRight:(CGFloat)right
{
    CGRect frame = self.frame;
    frame.origin.x = right - frame.size.width;
    self.frame = frame;
}

#pragma mark - Getters
- (CGSize)size
{
    return self.frame.size;
}

- (CGFloat)width
{
    return self.frame.size.width;
}

- (CGFloat)height
{
    return self.frame.size.height;
}

- (CGFloat)x
{
    return self.frame.origin.x;
}

- (CGFloat)y
{
    return self.frame.origin.y;
}

- (CGFloat)centerY
{
    return self.center.y;
}

- (CGFloat)centerX
{
    return self.center.x;
}

- (CGFloat)bottom
{
    return self.frame.size.height + self.y;
}

-(CGPoint)origin
{
    return  self.frame.origin;
}

- (CGFloat)right
{
    return self.frame.origin.x + self.frame.size.width;
}




- (void)setupCardShadowWithCornerRadius:(CGFloat)radius
                           shadowRadius:(CGFloat)shadowRadius
                          shadowOffset:(CGSize)shadowOffset
                           shadowColor:(UIColor *)shadowColor
{
    // 设置卡片圆角
    self.layer.cornerRadius = radius;
    self.layer.masksToBounds = YES; // 必须设为NO，否则阴影会被裁剪
    
    // 设置阴影属性
    self.layer.shadowColor = shadowColor.CGColor; // 阴影颜色
    self.layer.shadowOpacity = 0.3; // 阴影透明度，0-1之间，0.3是比较自然的效果
    self.layer.shadowOffset = shadowOffset; // 阴影偏移：宽为正向右，高为正向下
    self.layer.shadowRadius = shadowRadius; // 阴影模糊半径，值越大阴影越模糊
    
    // 设置阴影路径（提升性能，避免系统自动计算）
    UIBezierPath *shadowPath = [UIBezierPath bezierPathWithRoundedRect:self.bounds cornerRadius:radius];
    self.layer.shadowPath = shadowPath.CGPath;
}

@end
