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

// 卡片切换代理协议
@protocol CRModeCardViewDelegate <NSObject>
@optional
/// 卡片切换完成回调
/// @param index 切换后的卡片索引
/// @param mode 切换后的卡片数据模型
- (void)startModeDidSwitchToIndex:(NSInteger)index mode:(NSDictionary *)mode;

/// 卡片内的清洁模式切换回调
/// @param index 发生切换的卡片索引
/// @param modeValue 开始清洁模式
/// @param cleanModeValue  清洁强度
- (void)cleanModeDidChangeModeAtCardIndex:(NSInteger)index modeValue:(NSInteger)modeValue cleanModeValue:(NSInteger)cleanModeValue;
@end

@interface CRModeCardView : UIView
@property (nonatomic, weak) id<CRModeCardViewDelegate> delegate; // 代理对象
@property (nonatomic, assign) WPCleanModeType currentMode;
@property (nonatomic, copy) void (^modeChangedBlock)(WPCleanModeType mode);
- (instancetype)initWithFrame:(CGRect)frame modeModels:(NSArray<NSDictionary *> *)modes;
@end
