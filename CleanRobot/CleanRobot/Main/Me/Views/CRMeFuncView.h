//
//  CRMeFuncView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/22.
//

#import <UIKit/UIKit.h>

@protocol CRMeFuncViewDelegate <NSObject>

- (void)crMeFuncViewDelegateClick:(NSInteger)type;

@end

@interface CRMeFuncView : UIView
@property (nonatomic, weak) id <CRMeFuncViewDelegate> delegate;
- (void)configView;
@end
