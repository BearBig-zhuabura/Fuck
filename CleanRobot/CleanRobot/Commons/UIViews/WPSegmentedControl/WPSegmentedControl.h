//
//  WPSegmented.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/20.
//

#import <UIKit/UIKit.h>

@protocol WPSegmentedControlDelegate <NSObject>

@optional
- (void)WPSegmentedControlDelegateTap;

@end

@interface WPSegmentedControl : UIControl
@property(nonatomic, strong)NSArray *segmentTitles;
@property(nonatomic, assign)NSInteger selectedSegmentIndex;

- (instancetype)initWithFrame:(CGRect)frame radios:(CGFloat)radios selectedBgColor:(UIColor *)selectedBgColor selectedColor:(UIColor *)selectedColor;

@property (nonatomic, weak)id<WPSegmentedControlDelegate>delegate;
@end
