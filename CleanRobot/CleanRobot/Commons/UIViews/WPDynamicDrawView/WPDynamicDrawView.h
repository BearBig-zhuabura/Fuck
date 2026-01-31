//
//  WPDynamicDrawView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/23.
//

#import <UIKit/UIKit.h>

@interface WPDynamicDrawView : UIView
/// 添加线（支持动态追加）
- (void)addLineFromPoint:(CGPoint)startPoint toPoint:(CGPoint)endPoint lineColor:(UIColor *)color lineWidth:(CGFloat)width;
/// 添加点
- (void)addPointAt:(CGPoint)point pointColor:(UIColor *)color radius:(CGFloat)radius;
/// 添加图片
- (void)addImage:(UIImage *)image frame:(CGRect)frame cornerRadius:(CGFloat)radius;
/// 清空所有绘图
- (void)clearAllDraw;

- (void)configView;
@end
