//
//  CRDeviceItemCardView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import <UIKit/UIKit.h>
@class CRDeviceModel;
@interface CRDeviceItemCardView : UIView

- (void)configViewWithModel:(CRDeviceModel*)model;
- (void)configViewWithDeviceData:(NSDictionary*)data;
@end
