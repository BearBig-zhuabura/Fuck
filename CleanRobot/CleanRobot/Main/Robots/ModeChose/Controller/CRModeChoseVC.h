//
//  CRModeChoseVC.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/22.
//

#import "WPBaseViewController.h"

@protocol CRModeChoseVCDelegate <NSObject>

- (void)CRModeChoseVCDelegateSetMode:(NSDictionary*)mode;

@end

@interface CRModeChoseVC : WPBaseViewController
@property (nonatomic, copy)NSString *deviceId;
@property (nonatomic, copy)NSDictionary *modeData;
@property (nonatomic, weak)id<CRModeChoseVCDelegate> delegate;
@end
