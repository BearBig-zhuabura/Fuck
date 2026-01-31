//
//  WPRippleView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/23.
//

#import <UIKit/UIKit.h>

@interface WPRippleView : UIView
/// 中心圆点颜色
@property (nonatomic, strong) UIColor *centerDotColor;
/// 波纹颜色
@property (nonatomic, strong) UIColor *rippleColor;
/// 波纹数量
@property (nonatomic, assign) NSInteger rippleCount;
/// 波纹扩散时间（单次动画时长）
@property (nonatomic, assign) CGFloat rippleDuration;
- (void)configView;
@end
