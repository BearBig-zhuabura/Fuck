//
//  CRSetPasswordVC.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/14.
//

#import "WPBaseViewController.h"

@interface CRSetPasswordVC : WPBaseViewController
@property(nonatomic, copy)NSString *sourcePage;
@property(nonatomic, copy)NSString *email;
@property(nonatomic, copy)NSString *code;
@property(nonatomic, assign)NSInteger regionId;
@end
