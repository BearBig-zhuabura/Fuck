//
//  CRDeviceMoreVC.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/29.
//

#import "WPBaseViewController.h"
@class CRDeviceModel;
@interface CRDeviceMoreVC : WPBaseViewController
@property(nonatomic, assign)BOOL isConnectBluetooth;
@property(nonatomic, strong)CRDeviceModel *model;
@end
