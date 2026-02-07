//
//  CRChangeLanguageVC.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/7.
//

#import "WPBaseViewController.h"

@protocol CRChangeLanguageVCDelegate <NSObject>

- (void)crChangeLanguageVCDelegateWithLanguage:(NSString*)language;

@end

@interface CRChangeLanguageVC : WPBaseViewController
@property(nonatomic, weak)id<CRChangeLanguageVCDelegate> delegate;
@property(nonatomic, copy)NSString *language;
@end
