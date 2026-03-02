//
//  CRAgreementView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/16.
//

#import <UIKit/UIKit.h>
@protocol CRAgreementViewDelegate <NSObject>
- (void)crAgreementViewDelegateWithIsCheck:(BOOL)isCheck;
- (void)crAgreementViewDelegateWithClick:(NSInteger)tag;
@end
@interface CRAgreementView : UIView

- (void)configView;
@property(nonatomic,weak)id<CRAgreementViewDelegate>delegate;
@end
