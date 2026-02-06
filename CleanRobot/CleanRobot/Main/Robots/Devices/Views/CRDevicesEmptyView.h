//
//  CRDevicesEmptyView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/5.
//

#import <UIKit/UIKit.h>

@protocol CRDevicesEmptyViewDelegate <NSObject>

- (void)crDevicesEmptyViewDelegateAddClick;

@end

@interface CRDevicesEmptyView : UIView
@property(nonatomic, weak)id<CRDevicesEmptyViewDelegate>delegate;
- (void)configView;
@end
