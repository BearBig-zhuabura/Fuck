//
//  CRVerificationCodeVC.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/14.
//

#import "WPBaseViewController.h"

@interface CRVerificationCodeVC : WPBaseViewController
@property(nonatomic, copy)NSString *sourcePage;
@property(nonatomic, copy)NSString *emails;
@property(nonatomic, assign)NSInteger regionId;
@property(nonatomic, copy)NSString *nickName;
@property(nonatomic, copy)NSString *avatar;
@end
