//
//  WPLabel.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/12.
//

#import <UIKit/UIKit.h>

@interface WPLabel : UILabel

- (void)configView;
/// 内边距（上下左右），默认 UIEdgeInsetsZero
@property (nonatomic, assign) UIEdgeInsets padding;
/// 圆角半径，默认 0
@property (nonatomic, assign) CGFloat cornerRadius;
/// 边框宽度，默认 0
@property (nonatomic, assign) CGFloat borderWidth;
/// 边框颜色，默认 clearColor
@property (nonatomic, strong) UIColor *borderColor;
@end
