//
//  CRConnectProgressVC.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/3.
//

#import "WPBaseViewController.h"
@class WPBluetoothUtil;
@interface CRConnectProgressVC : WPBaseViewController
@property(nonatomic, copy)NSDictionary *device;
@property(nonatomic, copy)NSString *wifiSSID;
@property(nonatomic, copy)NSString *wifiBSSID;
@property(nonatomic, copy)NSString *wifiPwd;
@end
