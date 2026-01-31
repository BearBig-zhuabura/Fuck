//
//  WPDynamicDrawView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/23.
//

#import "WPDynamicDrawView.h"

@interface WPDynamicDrawView()

@end

@implementation WPDynamicDrawView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame
{
    if (self = [super initWithFrame:frame]) {
        [self layoutCustomViews];
    }
    return self;
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configView
{
    
}

#pragma mark - 1. 动态添加线（支持动画）
- (void)addLineFromPoint:(CGPoint)startPoint toPoint:(CGPoint)endPoint lineColor:(UIColor *)color lineWidth:(CGFloat)width
{
    // 1. 创建贝塞尔路径（描述线的形状）
    UIBezierPath *linePath = [UIBezierPath bezierPath];
    [linePath moveToPoint:startPoint];
    [linePath addLineToPoint:endPoint];
    linePath.lineWidth = width;
    linePath.lineCapStyle = kCGLineCapRound; // 端点圆角
    
    // 2. 创建ShapeLayer（承载路径）
    CAShapeLayer *lineLayer = [CAShapeLayer layer];
    lineLayer.path = linePath.CGPath;
    lineLayer.strokeColor = color.CGColor;
    lineLayer.fillColor = [UIColor clearColor].CGColor; // 线无填充色
    lineLayer.lineWidth = width;
    lineLayer.lineCap = kCALineCapRound;
    
    // 可选：添加画线动画
    CABasicAnimation *strokeAnim = [CABasicAnimation animationWithKeyPath:@"strokeEnd"];
    strokeAnim.fromValue = @0;
    strokeAnim.toValue = @1;
    strokeAnim.duration = 0.5; // 动画时长
    [lineLayer addAnimation:strokeAnim forKey:@"strokeAnim"];
    
    // 3. 添加到View的图层
    [self.layer addSublayer:lineLayer];
}

#pragma mark - 2. 动态添加点
- (void)addPointAt:(CGPoint)point pointColor:(UIColor *)color radius:(CGFloat)radius
{
    // 1. 贝塞尔路径（圆形点）
    UIBezierPath *pointPath = [UIBezierPath bezierPathWithArcCenter:point
                                                             radius:radius
                                                         startAngle:0
                                                           endAngle:M_PI * 2
                                                          clockwise:YES];
    // 2. ShapeLayer
    CAShapeLayer *pointLayer = [CAShapeLayer layer];
    pointLayer.path = pointPath.CGPath;
    pointLayer.fillColor = color.CGColor; // 点是填充色
    pointLayer.strokeColor = [UIColor clearColor].CGColor;
    
    // 3. 添加图层
    [self.layer addSublayer:pointLayer];
}

#pragma mark - 3. 动态添加图片（支持圆角/阴影）
- (void)addImage:(UIImage *)image frame:(CGRect)frame cornerRadius:(CGFloat)radius
{
    // 1. 创建图片图层
    CALayer *imageLayer = [CALayer layer];
    imageLayer.frame = frame;
    imageLayer.contents = (__bridge id)image.CGImage; // 设置图片内容
    imageLayer.contentsGravity = kCAGravityResizeAspectFill; // 等比例填充
    imageLayer.masksToBounds = YES; // 裁剪超出部分
    imageLayer.cornerRadius = radius; // 圆角
    
    // 可选：添加阴影
    imageLayer.shadowColor = [UIColor grayColor].CGColor;
    imageLayer.shadowOffset = CGSizeMake(2, 2);
    imageLayer.shadowOpacity = 0.5;
    imageLayer.shadowRadius = 3;
    
    // 2. 添加图层
    [self.layer addSublayer:imageLayer];
}

#pragma mark - 清空所有绘图
- (void)clearAllDraw
{
    // 移除所有子图层
    for (CALayer *layer in self.layer.sublayers) {
        [layer removeFromSuperlayer];
    }
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters



@end
