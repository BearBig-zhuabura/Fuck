//
//  CRDeviceInfoView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/29.
//

#import <UIKit/UIKit.h>
@class CRDeviceItemModel;
@protocol CRDeviceInfoViewDelegate <NSObject>

- (void)crDeviceInfoViewDelegateEditClick;

@end

@interface CRDeviceInfoView : UIView
@property(nonatomic, weak)id<CRDeviceInfoViewDelegate>delegate;
- (void)configViewWithModel:(CRDeviceItemModel*)model;
@end
