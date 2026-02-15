//
//  CRDevicesView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import <UIKit/UIKit.h>

@class CRDeviceItemModel;

@protocol CRDevicesViewDelegate <NSObject>
- (void)crDevicesViewDelegateWithModel:(CRDeviceItemModel*)model;
@end


@interface CRDevicesView : UIView
@property(nonatomic, weak)id<CRDevicesViewDelegate> delegate;
- (void)configViewWithData:(NSArray *)data;
- (void)configViewWithDeviceData:(NSDictionary*)data;
@end
