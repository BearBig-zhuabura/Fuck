//
//  CRLRItemCellView.h
//  CleanRobot
//
//  Created by YJKJ on 2026/2/9.
//

#import <UIKit/UIKit.h>

@interface CRLRItemCellView : UIView
- (instancetype)initWithFrame:(CGRect)frame isShowLine:(BOOL)isShowLine isShowSubTitle:(BOOL)isShowSubTitle isShowTipTitle:(BOOL)isShowTipTitle;
- (void)configViewWithTitle:(NSString*)title subTitle:(NSString*)subTitle tipTitle:(NSString*)tipTitle icon:(NSString*)icon;
@end
