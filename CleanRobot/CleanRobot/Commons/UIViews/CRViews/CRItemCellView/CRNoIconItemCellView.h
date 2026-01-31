//
//  CRNoIconItemCellView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/27.
//

#import <UIKit/UIKit.h>

@interface CRNoIconItemCellView : UIView
- (instancetype)initWithFrame:(CGRect)frame isShowLine:(BOOL)isShowLine;
- (void)configViewWithTitle:(NSString*)title subTitle:(NSString*)subTitle;
@end
