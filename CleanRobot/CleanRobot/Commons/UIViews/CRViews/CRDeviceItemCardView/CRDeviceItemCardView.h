//
//  CRDeviceItemCardView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import <UIKit/UIKit.h>
@class CRDeviceItemModel;
@interface CRDeviceItemCardView : UIView

- (void)configViewWithModel:(CRDeviceItemModel*)model;
- (void)configViewWithDeviceData:(NSDictionary*)data;
@end
