//
//  CRSelectView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/16.
//

#import <UIKit/UIKit.h>
@protocol CRSelectViewDelegate <NSObject>
- (void)crSelectViewDelegateDelegateWithIsCheck:(BOOL)isCheck;
@end
@interface CRSelectView : UIView
@property(nonatomic,weak)id<CRSelectViewDelegate>delegate;
- (void)configViewWithText:(NSString*)text;
@end
