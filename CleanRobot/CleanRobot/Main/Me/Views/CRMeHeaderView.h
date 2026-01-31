//
//  CRMeHeaderView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/22.
//

#import <UIKit/UIKit.h>
@class CRUserInfoModel;

@protocol CRMeHeaderViewDelegate <NSObject>

- (void)crMeHeaderViewDelegateWithEditClick;

@end

@interface CRMeHeaderView : UIView
@property(nonatomic, weak)id<CRMeHeaderViewDelegate> delegate;
- (void)configViewWithModel:(CRUserInfoModel*)model;
@end
