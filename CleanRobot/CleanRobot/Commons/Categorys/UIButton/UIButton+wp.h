//
//  UIButton+wp.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIButton (wp)
- (void)setImageAndTitleWithSpace:(float)space;
- (void)changeImageAndTitleWithSpace:(float)space;
- (void)centerImageAndTitleWithType:(NSInteger)type space:(float)space;
- (void)centerImageAndTitle;
- (void)wp_setButtonImageWithUrl:(NSString *)urlStr;
@end

NS_ASSUME_NONNULL_END
