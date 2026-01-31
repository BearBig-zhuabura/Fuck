//
//  CRDoubleBtnView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/18.
//

#import <UIKit/UIKit.h>

@protocol CRDoubleBtnViewDelegate <NSObject>

- (void)crDoubleBtnViewDelegateClick:(NSInteger)type;

@end

@interface CRDoubleBtnView : UIView
@property(nonatomic, weak)id<CRDoubleBtnViewDelegate> delegate;
- (void)configViewWithTitle1:(NSString*)title1 title2:(NSString*)title2;
@end
