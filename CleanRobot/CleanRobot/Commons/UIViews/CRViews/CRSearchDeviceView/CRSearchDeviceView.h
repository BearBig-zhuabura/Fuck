//
//  CRSearchDeviceView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/17.
//

#import <UIKit/UIKit.h>

@protocol CRSearchDeviceViewDelegate <NSObject>

- (void)crSearchDeviceViewDelegateWithTryAgainClick;

@end

@interface CRSearchDeviceView : UIView

- (void)configViewWithText:(NSString*)title desc:(NSString*)desc isHiddenBtn:(BOOL)isHiddenBtn;

@property(nonatomic, weak)id<CRSearchDeviceViewDelegate>delegate;
@end
