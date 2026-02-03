//
//  CRNetworkConfigVC.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/18.
//

#import "WPBaseViewController.h"
@class WPBluetoothUtil;
@interface CRNetworkConfigVC : WPBaseViewController
@property(nonatomic, strong)WPBluetoothUtil *bluetoothUtil;
@property(nonatomic, copy)NSDictionary *device;
@end
