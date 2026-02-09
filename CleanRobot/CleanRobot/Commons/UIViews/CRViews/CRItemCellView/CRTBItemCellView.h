//
//  CRTBItemCellView.h
//  CleanRobot
//
//  Created by YJKJ on 2026/2/9.
//

#import <UIKit/UIKit.h>

@interface CRTBItemCellView : UIView
- (instancetype)initWithFrame:(CGRect)frame isShowLine:(BOOL)isShowLine isShowSubTitle:(BOOL)isShowSubTitle;
- (void)configViewWithTitle:(NSString*)title icon:(NSString*)icon subTitle:(NSString*)subTitle;
@end
