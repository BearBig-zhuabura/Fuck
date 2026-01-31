//
//  CRRegionVC.h
//  Weapon
//
//  Created by weaponChen on 2026/1/13.
//

#import "WPBaseViewController.h"
@protocol WPBaseViewControllerDelegate<NSObject>

- (void)wpBaseViewControllerDelegateWithRegion:(NSString*)region regionId:(NSInteger)regionId;

@end

@interface CRRegionVC : WPBaseViewController
@property (nonatomic, assign) NSInteger selRegionId;
@property (nonatomic, weak) id<WPBaseViewControllerDelegate> delegate;
@end
