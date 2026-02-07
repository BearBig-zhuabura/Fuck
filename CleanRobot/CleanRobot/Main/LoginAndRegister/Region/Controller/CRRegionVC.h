//
//  CRRegionVC.h
//  Weapon
//
//  Created by weaponChen on 2026/1/13.
//

#import "WPBaseViewController.h"
@protocol CRRegionVCDelegate<NSObject>

- (void)crRegionVCDelegateWithRegion:(NSString*)region regionId:(NSInteger)regionId;

@end

@interface CRRegionVC : WPBaseViewController
@property (nonatomic, copy)NSString *titleKey;
@property (nonatomic, assign) NSInteger selRegionId;
@property (nonatomic, weak) id<CRRegionVCDelegate> delegate;
@end
