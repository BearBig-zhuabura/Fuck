//
//  WPDynamicDrawView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/23.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
/// 坐标映射模式（适配不同设备坐标系）
typedef NS_ENUM(NSInteger, WPCoordinateMappingMode) {
    WPCoordinateMappingModeNone = 0,          // 无映射（直接使用原始坐标）
    WPCoordinateMappingModeFitView = 1,       // 适配视图大小（等比缩放+居中）
    WPCoordinateMappingModeCustom = 2         // 自定义映射（传入缩放/偏移参数）
};
@interface WPDynamicDrawView : UIView
/// 外围轮廓线颜色（默认黑色）
@property (nonatomic, strong) UIColor *outlineColor;
/// 外围轮廓线宽度（默认2pt）
@property (nonatomic, assign) CGFloat outlineLineWidth;
/// 普通线路线宽度（默认1pt）
@property (nonatomic, assign) CGFloat pathLineWidth;
/// 点的半径（默认3pt）
@property (nonatomic, assign) CGFloat pointRadius;

#pragma mark - 核心绘制方法
/// 绘制外围轮廓（专属方法，只会绘制一次，重复调用会覆盖）
/// @param points 轮廓点数组（NSValue包装的CGPoint）
/// @param mappingMode 坐标映射模式
- (void)drawOutlineWithPoints:(NSArray<NSValue *> *)points mappingMode:(WPCoordinateMappingMode)mappingMode;

/// 实时绘制路径线（支持批量/单点追加）
/// @param points 路径点数组（NSValue包装的CGPoint）
/// @param color 路径颜色
/// @param mappingMode 坐标映射模式
- (void)drawRealTimePathWithPoints:(NSArray<NSValue *> *)points color:(UIColor *)color mappingMode:(WPCoordinateMappingMode)mappingMode;

/// 批量绘制点（优化大量点性能）
/// @param points 点数组（NSValue包装的CGPoint）
/// @param colors 颜色数组（与点一一对应，数量不一致则用默认色）
/// @param mappingMode 坐标映射模式
- (void)drawBatchPoints:(NSArray<NSValue *> *)points colors:(NSArray<UIColor *> *)colors mappingMode:(WPCoordinateMappingMode)mappingMode;

/// 绘制单个点
/// @param point 点坐标
/// @param color 点颜色
/// @param mappingMode 坐标映射模式
- (void)drawSinglePoint:(CGPoint)point color:(UIColor *)color mappingMode:(WPCoordinateMappingMode)mappingMode;

#pragma mark - 辅助方法
/// 清空所有绘制内容（保留轮廓/清空轮廓可选）
/// @param keepOutline 是否保留外围轮廓
- (void)clearAllDrawingsWithKeepOutline:(BOOL)keepOutline;

/// 自定义坐标映射（手动设置缩放和偏移）
/// @param scale 缩放比例
/// @param offset 偏移量
- (void)setCustomMappingScale:(CGFloat)scale offset:(CGPoint)offset;

@end

NS_ASSUME_NONNULL_END
