//
//  CRPasswordView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/16.
//

#import <UIKit/UIKit.h>
@protocol CRPasswordViewDelegate <NSObject>
- (void)crPasswordViewDelegateWithPwd:(NSString*)pwd isValid:(BOOL)isValid type:(NSInteger)type;
@end
@interface CRPasswordView : UIView
- (instancetype)initWithFrame:(CGRect)frame isShowLeftIcon:(BOOL)isShowLeftIcon type:(NSInteger)type;
- (void)configViewWithPwd:(NSString*)pwd;
@property(nonatomic,weak)id<CRPasswordViewDelegate> delegate;
@end
