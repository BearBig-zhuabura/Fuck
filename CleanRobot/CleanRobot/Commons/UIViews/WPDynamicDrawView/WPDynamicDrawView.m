//
//  WPDynamicDrawView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/23.
//

#import "WPDynamicDrawView.h"
#import <CoreGraphics/CoreGraphics.h>

@interface WPDynamicDrawView ()

/// 轮廓相关
@property (nonatomic, strong) NSArray<NSValue *> *outlinePoints;
@property (nonatomic, assign) CGRect outlineOriginalRect; // 轮廓原始坐标范围

/// 路径相关（用CAShapeLayer优化性能）
@property (nonatomic, strong) NSMutableArray<CAShapeLayer *> *pathLayers;

/// 点相关（用CATiledLayer/批量绘制优化大量点）
@property (nonatomic, strong) CATiledLayer *pointLayer;
@property (nonatomic, strong) NSMutableArray<NSDictionary *> *allPoints;

/// 坐标映射参数
@property (nonatomic, assign) WPCoordinateMappingMode currentMappingMode;
@property (nonatomic, assign) CGFloat customScale;
@property (nonatomic, assign) CGPoint customOffset;

@end

@implementation WPDynamicDrawView

#pragma mark - 初始化
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self commonInit];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
        [self commonInit];
    }
    return self;
}

- (void)commonInit {
    // 默认样式
    self.backgroundColor = [UIColor whiteColor];
    self.outlineColor = [UIColor blackColor];
    self.outlineLineWidth = 2.0;
    self.pathLineWidth = 1.0;
    self.pointRadius = 3.0;
    
    // 初始化图层和数据
    self.pathLayers = [NSMutableArray array];
    self.allPoints = [NSMutableArray array];
    
    // 🌟 修复CATiledLayer代理内存问题：使用弱引用+手动管理
    self.pointLayer = [CATiledLayer layer];
    self.pointLayer.tileSize = CGSizeMake(256, 256);
    // 关键：不能直接设置delegate为self，改用drawLayer:inContext:的替代方案
    [self.layer addSublayer:self.pointLayer];
    
    // 默认映射参数
    self.customScale = 1.0;
    self.customOffset = CGPointZero;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.pointLayer.frame = self.bounds;
    // 重新计算映射参数（视图大小变化时）
    if (self.outlinePoints.count > 0 && self.currentMappingMode == WPCoordinateMappingModeFitView) {
        [self calculateFitViewMapping];
    }
    // 布局完成后刷新绘制
    [self refreshDrawings];
}

#pragma mark - 核心修复：移除CATiledLayer的delegate依赖（根源问题）
// 替代CATiledLayer的delegate绘制，改用直接绘制到layer
- (void)refreshDrawings {
    // 清空点图层
    [self.pointLayer.sublayers makeObjectsPerformSelector:@selector(removeFromSuperlayer)];
    
    // 批量绘制点（改用CAShapeLayer批量绘制，避免delegate野指针）
    CAShapeLayer *pointsLayer = [CAShapeLayer layer];
    UIBezierPath *pointsPath = [UIBezierPath bezierPath];
    
    for (NSDictionary *pointInfo in self.allPoints) {
        CGPoint p = [pointInfo[@"point"] CGPointValue];
        [pointsPath addArcWithCenter:p
                              radius:self.pointRadius
                          startAngle:0
                            endAngle:M_PI * 2
                           clockwise:YES];
    }
    
    pointsLayer.path = pointsPath.CGPath;
    pointsLayer.fillColor = [UIColor redColor].CGColor; // 批量填充色（如果需要不同色，拆分为多个layer）
    [self.pointLayer addSublayer:pointsLayer];
}

#pragma mark - 外围轮廓绘制
- (void)drawOutlineWithPoints:(NSArray<NSValue *> *)points mappingMode:(WPCoordinateMappingMode)mappingMode {
    if (points.count < 2) {
        NSLog(@"⚠️ 轮廓至少需要2个点");
        return;
    }
    
    // 保存原始轮廓点和映射模式
    self.outlinePoints = points;
    self.currentMappingMode = mappingMode;
    
    // 计算轮廓原始坐标范围（用于适配视图）
    self.outlineOriginalRect = [self calculatePointsBoundingRect:points];
    
    // 计算映射参数
    if (mappingMode == WPCoordinateMappingModeFitView) {
        [self calculateFitViewMapping];
    }
    
    // 绘制轮廓（用专属Layer，避免重绘）
    [self drawOutlineLayer];
}

/// 计算点集的包围盒
- (CGRect)calculatePointsBoundingRect:(NSArray<NSValue *> *)points {
    CGFloat minX = CGFLOAT_MAX, minY = CGFLOAT_MAX;
    CGFloat maxX = CGFLOAT_MIN, maxY = CGFLOAT_MIN;
    
    for (NSValue *val in points) {
        CGPoint p = [val CGPointValue];
        minX = MIN(minX, p.x);
        minY = MIN(minY, p.y);
        maxX = MAX(maxX, p.x);
        maxY = MAX(maxY, p.y);
    }
    return CGRectMake(minX, minY, maxX - minX, maxY - minY);
}

/// 计算适配视图的映射参数（等比缩放+居中）
- (void)calculateFitViewMapping {
    CGRect outlineRect = self.outlineOriginalRect;
    CGRect viewRect = self.bounds;
    
    // 计算缩放比例（等比适配）
    CGFloat scaleX = viewRect.size.width / outlineRect.size.width;
    CGFloat scaleY = viewRect.size.height / outlineRect.size.height;
    CGFloat scale = MIN(scaleX, scaleY) * 0.95; // 留5%边距
    
    // 计算偏移（居中）
    CGFloat offsetX = viewRect.origin.x + (viewRect.size.width - outlineRect.size.width * scale) / 2 - outlineRect.origin.x * scale;
    CGFloat offsetY = viewRect.origin.y + (viewRect.size.height - outlineRect.size.height * scale) / 2 - outlineRect.origin.y * scale;
    
    self.customScale = scale;
    self.customOffset = CGPointMake(offsetX, offsetY);
}

/// 绘制轮廓Layer
- (void)drawOutlineLayer {
    // 移除旧轮廓Layer
    [self.layer.sublayers enumerateObjectsUsingBlock:^(CALayer * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if ([obj.name isEqualToString:@"outlineLayer"]) {
            [obj removeFromSuperlayer];
            *stop = YES;
        }
    }];
    
    // 创建新轮廓Layer
    CAShapeLayer *outlineLayer = [CAShapeLayer layer];
    outlineLayer.name = @"outlineLayer";
    outlineLayer.strokeColor = self.outlineColor.CGColor;
    outlineLayer.fillColor = [UIColor clearColor].CGColor;
    outlineLayer.lineWidth = self.outlineLineWidth;
    
    UIBezierPath *path = [UIBezierPath bezierPath];
    for (NSInteger i = 0; i < self.outlinePoints.count; i++) {
        CGPoint p = [self mapPoint:[self.outlinePoints[i] CGPointValue]];
        if (i == 0) {
            [path moveToPoint:p];
        } else {
            [path addLineToPoint:p];
        }
    }
    // 闭合轮廓
    [path closePath];
    outlineLayer.path = path.CGPath;
    
    [self.layer insertSublayer:outlineLayer below:self.pointLayer];
}

#pragma mark - 实时路径绘制
- (void)drawRealTimePathWithPoints:(NSArray<NSValue *> *)points color:(UIColor *)color mappingMode:(WPCoordinateMappingMode)mappingMode {
    if (points.count < 2) {
        NSLog(@"⚠️ 路径至少需要2个点");
        return;
    }
    if (!color) color = [UIColor blackColor];
    
    // 更新映射模式
    if (mappingMode != WPCoordinateMappingModeNone) {
        self.currentMappingMode = mappingMode;
    }
    
    // 创建路径Layer
    CAShapeLayer *pathLayer = [CAShapeLayer layer];
    pathLayer.strokeColor = color.CGColor;
    pathLayer.fillColor = [UIColor clearColor].CGColor;
    pathLayer.lineWidth = self.pathLineWidth;
    pathLayer.lineCap = kCALineCapRound; // 线条端点圆润
    pathLayer.lineJoin = kCALineJoinRound; // 线条拐角圆润
    
    // 构建路径（映射坐标）
    UIBezierPath *path = [UIBezierPath bezierPath];
    for (NSInteger i = 0; i < points.count; i++) {
        CGPoint p = [self mapPoint:[points[i] CGPointValue]];
        if (i == 0) {
            [path moveToPoint:p];
        } else {
            [path addLineToPoint:p];
        }
    }
    pathLayer.path = path.CGPath;
    
    // 添加到图层并保存
    [self.layer insertSublayer:pathLayer below:self.pointLayer];
    [self.pathLayers addObject:pathLayer];
}

#pragma mark - 点绘制（批量+单点）
- (void)drawBatchPoints:(NSArray<NSValue *> *)points colors:(NSArray<UIColor *> *)colors mappingMode:(WPCoordinateMappingMode)mappingMode {
    if (points.count == 0) return;
    
    // 更新映射模式
    if (mappingMode != WPCoordinateMappingModeNone) {
        self.currentMappingMode = mappingMode;
    }
    
    // 批量添加点（映射坐标）
    for (NSInteger i = 0; i < points.count; i++) {
        CGPoint originalPoint = [points[i] CGPointValue];
        CGPoint mappedPoint = [self mapPoint:originalPoint];
        UIColor *color = (i < colors.count) ? colors[i] : [UIColor redColor];
        
        [self.allPoints addObject:@{
            @"point": [NSValue valueWithCGPoint:mappedPoint],
            @"color": color
        }];
    }
    
    // 刷新点图层
    [self refreshDrawings];
}

- (void)drawSinglePoint:(CGPoint)point color:(UIColor *)color mappingMode:(WPCoordinateMappingMode)mappingMode {
    [self drawBatchPoints:@[[NSValue valueWithCGPoint:point]]
                   colors:(color ? @[color] : @[[UIColor redColor]])
             mappingMode:mappingMode];
}

#pragma mark - 坐标映射核心方法
- (CGPoint)mapPoint:(CGPoint)originalPoint {
    switch (self.currentMappingMode) {
        case WPCoordinateMappingModeNone:
            return originalPoint;
            
        case WPCoordinateMappingModeFitView:
        case WPCoordinateMappingModeCustom:
            return CGPointMake(
                originalPoint.x * self.customScale + self.customOffset.x,
                originalPoint.y * self.customScale + self.customOffset.y
            );
    }
}

#pragma mark - 自定义映射设置
- (void)setCustomMappingScale:(CGFloat)scale offset:(CGPoint)offset {
    self.customScale = scale;
    self.customOffset = offset;
    self.currentMappingMode = WPCoordinateMappingModeCustom;
    
    // 重新绘制轮廓和路径
    if (self.outlinePoints.count > 0) {
        [self drawOutlineLayer];
    }
    for (CAShapeLayer *pathLayer in self.pathLayers) {
        [pathLayer removeFromSuperlayer];
    }
    [self.pathLayers removeAllObjects];
    
    // 刷新点图层
    [self refreshDrawings];
}

#pragma mark - 清空绘制内容
- (void)clearAllDrawingsWithKeepOutline:(BOOL)keepOutline {
    // 清空路径
    for (CAShapeLayer *layer in self.pathLayers) {
        [layer removeFromSuperlayer];
    }
    [self.pathLayers removeAllObjects];
    
    // 清空点
    [self.allPoints removeAllObjects];
    [self refreshDrawings];
    
    // 清空轮廓（可选）
    if (!keepOutline) {
        [self.layer.sublayers enumerateObjectsUsingBlock:^(CALayer * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if ([obj.name isEqualToString:@"outlineLayer"]) {
                [obj removeFromSuperlayer];
            }
        }];
        self.outlinePoints = nil;
        self.outlineOriginalRect = CGRectZero;
    }
}

@end
