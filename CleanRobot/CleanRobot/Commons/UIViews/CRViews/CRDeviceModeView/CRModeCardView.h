//
//  CRModeCardView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/24.
//

#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, WPCleanModeType) {
    WPCleanModeTypeNormal = 1,
    WPCleanModeTypeEco = 2,
    WPCleanModeTypeDeep = 3
};

@interface CRModeCardView : UIView
@property (nonatomic, assign, readonly) WPCleanModeType currentMode;
@property (nonatomic, copy) void (^modeChangedBlock)(WPCleanModeType mode);

- (void)configureWithData:(NSDictionary *)mode;
- (void)updateSizeWithScale:(CGFloat)scale;
- (void)setCurrentMode:(WPCleanModeType)mode animated:(BOOL)animated;

@end
