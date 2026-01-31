//
//  UIButton+wp.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import "UIButton+wp.h"

@implementation UIButton (wp)

//设置图片和文字的间距
- (void)setImageAndTitleWithSpace:(float)space
{
    UIButtonConfiguration *config = self.configuration ?: [UIButtonConfiguration plainButtonConfiguration];
            config.imagePadding = space;
    self.configuration = config;
}

//居中  1 图片在下  2图片在上
- (void)centerImageAndTitleWithType:(NSInteger)type space:(float)space
{
    UIButtonConfiguration *config = self.configuration ?: [UIButtonConfiguration plainButtonConfiguration];
    config.imagePlacement = type == 1? NSDirectionalRectEdgeBottom:NSDirectionalRectEdgeTop;
            config.imagePadding = space;
    self.configuration = config;
}

//左右调换
- (void)changeImageAndTitleWithSpace:(float)space
{
    UIButtonConfiguration *config = self.configuration ?: [UIButtonConfiguration plainButtonConfiguration];
            config.imagePlacement = NSDirectionalRectEdgeTrailing; // 图片在右
            config.imagePadding = space;
    self.configuration = config;
}


- (void)centerImageAndTitle
{
    const int DEFAULT_SPACE = 0.0f;
    [self centerImageAndTitleWithType:1 space:DEFAULT_SPACE];
}


- (void)wp_setButtonImageWithUrl:(NSString *)urlStr
{
    NSURL * url = [NSURL URLWithString:urlStr];
    // 根据图片的url下载图片数据
    dispatch_queue_t xrQueue = dispatch_queue_create("loadImage", NULL); // 创建GCD线程队列
    dispatch_async(xrQueue, ^{
        
        // 异步下载图片
        UIImage * img = [UIImage imageWithData:[NSData dataWithContentsOfURL:url]];
        UIImage *targetImage = [self originImage:img scaleToSize:CGSizeMake(15, 15)];
        // 主线程刷新UI
        dispatch_async(dispatch_get_main_queue(), ^{
            [self setImage:targetImage forState:UIControlStateNormal];
        });
    });
}

//改变图片的尺寸
-(UIImage*)originImage:(UIImage *)image scaleToSize:(CGSize)size
{
    UIGraphicsBeginImageContext(size);
    [image drawInRect:CGRectMake(0, 0, size.width, size.height)];
    UIImage* scaledImage = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return scaledImage;
}

@end
