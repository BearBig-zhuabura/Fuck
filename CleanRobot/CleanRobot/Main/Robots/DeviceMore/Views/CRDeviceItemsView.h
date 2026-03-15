//
//  CRDeviceItemsView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/30.
//

#import <UIKit/UIKit.h>
@protocol CRDeviceItemsViewDelegate <NSObject>

- (void)crDeviceItemsViewDelegateClick:(NSInteger)tag;
- (void)crDeviceItemsViewDelegate5Click:(NSInteger)tag;

@end
@interface CRDeviceItemsView : UIView
@property(nonatomic, weak)id <CRDeviceItemsViewDelegate> delegate;
- (void)configView;
@end
