//
//  CRWifiNameView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import <UIKit/UIKit.h>
@protocol CRTextFiledViewDelegate <NSObject>
- (void)crTextFiledViewDelegateWithText:(NSString*)text isValid:(BOOL)isValid;
@end
@interface CRTextFiledView : UIView

- (void)configViewWithText:(NSString *)text;
@property(weak,nonatomic)id<CRTextFiledViewDelegate> delegate;
@end
