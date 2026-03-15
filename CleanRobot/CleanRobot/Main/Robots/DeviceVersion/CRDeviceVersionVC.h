//
//  CRDeviceVersionVC.h
//  CleanRobot
//
//  Created by weaponChen on 2026/3/15.
//

#import "WPBaseViewController.h"

@interface CRDeviceVersionVC : WPBaseViewController
@property(nonatomic, assign)BOOL isConnectBluetooth;
@property(nonatomic, copy)NSString *deviceId;
@end
