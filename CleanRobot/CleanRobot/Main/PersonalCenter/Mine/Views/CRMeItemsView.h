//
//  CRMeItemsView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/22.
//

#import <UIKit/UIKit.h>

@protocol CRMeItemsViewDelegate <NSObject>

- (void)crMeItemsViewDelegateClick:(NSInteger)tag;

@end

@interface CRMeItemsView : UIView
@property(nonatomic, weak)id <CRMeItemsViewDelegate> delegate;
- (void)configView;
@end
