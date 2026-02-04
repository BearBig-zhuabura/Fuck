//
//  CRConnectDeviceView.h
//  CleanRobot
//
//  Created by YJKJ on 2026/2/4.
//

#import <UIKit/UIKit.h>

@protocol CRConnectDeviceViewDelegate <NSObject>

- (void)crConnectDeviceViewDelegateWithStartClick;

- (void)crConnectDeviceViewDelegateWithTryAgainClick;

@end

@interface CRConnectDeviceView : UIView

- (void)configViewWithText:(NSString*)title desc:(NSString*)desc isConnectSuccess:(BOOL)isConnectSuccess isHiddenBtn:(BOOL)isHiddenBtn;

@property(nonatomic, weak)id<CRConnectDeviceViewDelegate>delegate;
@end
