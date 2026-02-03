//
//  CRConnectProgressVC.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/3.
//

#import "WPBaseViewController.h"
@class WPBluetoothUtil;
@interface CRConnectProgressVC : WPBaseViewController
@property(nonatomic, strong)WPBluetoothUtil *bluetoothUtil;
@property(nonatomic, copy)NSDictionary *device;
@end
