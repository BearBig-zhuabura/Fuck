//
//  CRSettingsVC.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/26.
//

#import "WPBaseViewController.h"
@protocol CRSettingsVCDelegate <NSObject>

- (void)crSettingsVCDelegateWithChangeLanguage;

@end
@interface CRSettingsVC : WPBaseViewController
@property (nonatomic,weak)id<CRSettingsVCDelegate> delegate;
@end
