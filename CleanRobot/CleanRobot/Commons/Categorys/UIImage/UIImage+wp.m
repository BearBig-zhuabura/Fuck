//
//  UIImage+wp.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/29.
//

#import "UIImage+wp.h"

@implementation UIImage (wp)
+ (UIImage *)imageWithOriginalImage:(UIImage *)originalImage tintColor:(UIColor *)color
{
    if (!originalImage || !color) {
        return originalImage; // 入参为空时返回原图，避免崩溃
    }
    
    // 设置图片为模板模式（让颜色可替换）
    UIImage *templateImage = [originalImage imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    
    // 创建图形上下文
    UIGraphicsBeginImageContextWithOptions(originalImage.size, NO, originalImage.scale);
    
    // 设置目标颜色并绘制图片
    [color setFill];
    CGRect rect = CGRectMake(0, 0, originalImage.size.width, originalImage.size.height);
    UIRectFill(rect); // 填充目标颜色
    [templateImage drawInRect:rect blendMode:kCGBlendModeDestinationIn alpha:1.0]; // 保留原图Alpha通道
    
    // 从上下文提取新图片
    UIImage *tintedImage = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    
    return tintedImage;
}

- (UIImage *)tintWithColor:(UIColor *)color
{
    return [UIImage imageWithOriginalImage:self tintColor:color];
}
@end
