//
//  WPSegmented.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/20.
//

#import <UIKit/UIKit.h>

@interface WPSegmentedControl : UIControl
@property(nonatomic, strong)NSArray *segmentTitles;
@property(nonatomic, assign)NSInteger selectedSegmentIndex;

- (instancetype)initWithFrame:(CGRect)frame radios:(CGFloat)radios selectedBgColor:(UIColor *)selectedBgColor selectedColor:(UIColor *)selectedColor;
@end
