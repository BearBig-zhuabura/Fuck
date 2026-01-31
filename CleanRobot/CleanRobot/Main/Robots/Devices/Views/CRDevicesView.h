//
//  CRDevicesView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import <UIKit/UIKit.h>
@protocol CRDevicesViewDelegate <NSObject>
- (void)crDevicesViewDelegateWithDeviceName:(NSString*)deviceName deviceId:(NSString*)deviceId;
@end


@interface CRDevicesView : UIView
@property(nonatomic, weak)id<CRDevicesViewDelegate> delegate;
- (void)configViewWithData:(NSArray *)data;
@end
