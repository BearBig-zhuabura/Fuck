//
//  UIView+wp.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIView (wp)
@property (nonatomic, assign) CGSize size;
@property (nonatomic, assign) CGFloat width;
@property (nonatomic, assign) CGFloat height;
@property (nonatomic, assign) CGFloat x;
@property (nonatomic, assign) CGFloat y;
@property (nonatomic, assign) CGFloat centerX;
@property (nonatomic, assign) CGFloat centerY;
@property (nonatomic, assign) CGPoint origin;
@property (nonatomic, assign) CGFloat right;
@property (nonatomic, assign) CGFloat bottom;
/**
 UIView 设置卡片式阴影
 @param radius 卡片圆角大小
 @param shadowRadius 阴影模糊半径
 @param shadowOffset 阴影偏移量
 @param shadowColor 阴影颜色
 */
- (void)setupCardShadowWithCornerRadius:(CGFloat)radius
                           shadowRadius:(CGFloat)shadowRadius
                          shadowOffset:(CGSize)shadowOffset
                           shadowColor:(UIColor *)shadowColor;
@end

NS_ASSUME_NONNULL_END
