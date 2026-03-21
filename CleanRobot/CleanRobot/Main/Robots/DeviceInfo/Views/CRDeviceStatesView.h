//
//  CRDeviceStatesView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/20.
//

#import <UIKit/UIKit.h>
@class CRDeviceModel;
@interface CRDeviceStatesView : UIView

- (void)configViewWithModel:(CRDeviceModel*)model;

- (void)configViewWithData:(NSDictionary*)data;

- (void)resetChargeValue;

@end
