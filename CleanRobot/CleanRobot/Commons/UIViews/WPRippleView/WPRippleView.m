//
//  WPRippleView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/23.
//

#import "WPRippleView.h"

@interface WPRippleView()

@end

@implementation WPRippleView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame
{
    if (self = [super initWithFrame:frame]) {
        // 默认样式配置
        self.centerDotColor = [UIColor orangeColor];
        self.rippleColor = [UIColor colorWithRed:1.0 green:0.5 blue:0.0 alpha:0.3];
        self.rippleCount = 3;
        self.rippleDuration = 2.0;
        self.backgroundColor = [UIColor clearColor];
        
        // 初始化中心圆点和波纹
        [self setupCenterDot];
        [self setupRippleLayers];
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

#pragma mark - Private Methods
#pragma mark - 绘制中心圆点
- (void)setupCenterDot
{
    CGFloat dotRadius = self.bounds.size.width * 0.15; // 中心圆点半径为视图宽度的15%
    CGPoint dotCenter = CGPointMake(self.bounds.size.width/2, self.bounds.size.height/2);
    
    // 创建圆点路径
    UIBezierPath *dotPath = [UIBezierPath bezierPathWithArcCenter:dotCenter
                                                           radius:dotRadius
                                                       startAngle:0
                                                         endAngle:M_PI * 2
                                                        clockwise:YES];
    
    // 创建圆点图层
    CAShapeLayer *dotLayer = [CAShapeLayer layer];
    dotLayer.path = dotPath.CGPath;
    dotLayer.fillColor = self.centerDotColor.CGColor;
    [self.layer addSublayer:dotLayer];
}

#pragma mark - 创建波纹图层并添加动画
- (void)setupRippleLayers
{
    CGPoint rippleCenter = CGPointMake(self.bounds.size.width/2, self.bounds.size.height/2);
    CGFloat maxRippleRadius = self.bounds.size.width * 0.8; // 最大波纹半径为视图宽度的80%
    
    for (NSInteger i = 0; i < self.rippleCount; i++) {
        // 创建波纹路径（初始半径为0，动画中放大到maxRippleRadius）
        UIBezierPath *ripplePath = [UIBezierPath bezierPathWithArcCenter:rippleCenter
                                                                  radius:0
                                                              startAngle:0
                                                                endAngle:M_PI * 2
                                                               clockwise:YES];
        
        // 创建波纹图层
        CAShapeLayer *rippleLayer = [CAShapeLayer layer];
        rippleLayer.path = ripplePath.CGPath;
        rippleLayer.fillColor = self.rippleColor.CGColor;
        rippleLayer.opacity = 0.0; // 初始完全透明
        [self.layer addSublayer:rippleLayer];
        
        // 添加扩散动画
        [self addRippleAnimationToLayer:rippleLayer maxRadius:maxRippleRadius delay:i * self.rippleDuration / self.rippleCount];
    }
}

#pragma mark - 配置波纹扩散动画
- (void)addRippleAnimationToLayer:(CAShapeLayer *)layer maxRadius:(CGFloat)maxRadius delay:(CGFloat)delay
{
    // 缩放动画（从0到maxRadius）
    CABasicAnimation *scaleAnim = [CABasicAnimation animationWithKeyPath:@"path"];
    CGPoint center = CGPointMake(self.bounds.size.width/2, self.bounds.size.height/2);
    UIBezierPath *endPath = [UIBezierPath bezierPathWithArcCenter:center
                                                           radius:maxRadius
                                                       startAngle:0
                                                         endAngle:M_PI * 2
                                                        clockwise:YES];
    scaleAnim.fromValue = (__bridge id)layer.path;
    scaleAnim.toValue = (__bridge id)endPath.CGPath;
    scaleAnim.duration = self.rippleDuration;
    scaleAnim.beginTime = CACurrentMediaTime() + delay;
    scaleAnim.repeatCount = HUGE_VALF; // 无限重复
    scaleAnim.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut];
    
    // 透明度动画（从0.5到0）
    CABasicAnimation *opacityAnim = [CABasicAnimation animationWithKeyPath:@"opacity"];
    opacityAnim.fromValue = @0.5;
    opacityAnim.toValue = @0.0;
    opacityAnim.duration = self.rippleDuration;
    opacityAnim.beginTime = CACurrentMediaTime() + delay;
    opacityAnim.repeatCount = HUGE_VALF;
    opacityAnim.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut];
    
    // 添加动画到图层
    [layer addAnimation:scaleAnim forKey:@"rippleScaleAnim"];
    [layer addAnimation:opacityAnim forKey:@"rippleOpacityAnim"];
}

#pragma mark - Setters


#pragma mark - Getters



@end
