//
//  CRModeScrollView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/24.
//

#import <UIKit/UIKit.h>

@class CRModeScrollView;
// 卡片切换代理协议
@protocol CRModeScrollViewDelegate <NSObject>
@optional
/// 卡片切换完成回调
/// @param scrollView 滚动视图
/// @param index 切换后的卡片索引
/// @param mode 切换后的卡片数据模型
- (void)cleanModeScrollView:(CRModeScrollView *)scrollView didSwitchToIndex:(NSInteger)index mode:(NSDictionary *)mode;

/// 卡片内的清洁模式切换回调
/// @param scrollView 滚动视图
/// @param index 发生切换的卡片索引
/// @param mode 切换后的清洁模式
- (void)cleanModeScrollView:(CRModeScrollView *)scrollView didChangeModeAtCardIndex:(NSInteger)index mode:(NSInteger)mode;
@end
@interface CRModeScrollView : UIView
@property (nonatomic, weak) id<CRModeScrollViewDelegate> delegate; // 代理对象
@property (nonatomic, assign) NSInteger currentIndex;
- (instancetype)initWithModeModels:(NSArray<NSDictionary *> *)modes;
@end
