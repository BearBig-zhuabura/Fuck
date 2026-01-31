//
//  CROnDeviceView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/17.
//

#import <UIKit/UIKit.h>
@protocol CRConnectTipViewDelegate <NSObject>
- (void)crConnectTipViewDelegateWithStep:(NSInteger)step;
@end
@interface CRConnectTipView : UIView
@property(nonatomic, weak)id<CRConnectTipViewDelegate> delegate;
- (void)configViewWithStep:(NSInteger)step;
@end
