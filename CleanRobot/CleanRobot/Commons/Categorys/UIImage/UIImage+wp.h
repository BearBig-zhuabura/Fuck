//
//  UIImage+wp.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/29.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIImage (wp)
/**
 公共方法：修改图片的颜色（不新增图标文件）
 @param color 目标颜色
 @return 替换颜色后的新图片
 */
+ (UIImage *)imageWithOriginalImage:(UIImage *)originalImage tintColor:(UIColor *)color;

/**
 便捷方法：修改当前图片实例的颜色（链式调用更方便）
 @param color 目标颜色
 @return 替换颜色后的新图片
 */
- (UIImage *)tintWithColor:(UIColor *)color;
@end

NS_ASSUME_NONNULL_END
