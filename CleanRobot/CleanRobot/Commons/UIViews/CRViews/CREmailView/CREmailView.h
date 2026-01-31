//
//  CREmailView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/15.
//

#import <UIKit/UIKit.h>
@protocol CREmailViewDelegate <NSObject>
- (void)crEmailViewDelegateWithText:(NSString*)text isValid:(BOOL)isValid;
@end
@interface CREmailView : UIView

- (void)configViewWithText:(NSString*)text;
@property(weak,nonatomic)id<CREmailViewDelegate> delegate;
@end
