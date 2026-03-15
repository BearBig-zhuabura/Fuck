//
//  CRModeInfoVC.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/26.
//

#import "WPBaseViewController.h"

@interface CRModeInfoVC : WPBaseViewController
@property(nonatomic, assign)BOOL isConnectBluetooth;
@property(nonatomic, copy)NSString *deviceId;
@end
