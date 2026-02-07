//
//  CRModifyTextVC.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/30.
//

#import "WPBaseViewController.h"

@interface CRModifyTextVC : WPBaseViewController
@property(nonatomic, copy)NSString *titleKey;
@property(nonatomic, copy)NSString *text;
@property(nonatomic, assign)NSInteger textLength;
@property(nonatomic, copy)NSString *textTitle;
@end
