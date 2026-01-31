//
//  CRItemCellView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/22.
//

#import <UIKit/UIKit.h>

@interface CRItemCellView : UIView
- (instancetype)initWithFrame:(CGRect)frame isShowLine:(BOOL)isShowLine;
- (void)configViewWithTitle:(NSString*)title icon:(NSString*)icon isGraying:(BOOL)isGraying;
@end
