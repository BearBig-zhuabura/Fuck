//
//  CRModalSelectView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/7.
//

#import <UIKit/UIKit.h>

typedef void(^CRModalSelectCompletion)(NSInteger selectedIndex, NSString *selectedValue);

@interface CRModalSelectView : UIView

- (void)configView;

/// 快速创建弹窗
/// @param title 弹窗标题（如"Time Format"）
/// @param dataSource 选项数据源（如@[@"12-hour format", @"24-hour format"]）
/// @param value 默认选中的value
/// @param completion 选择完成回调
+ (void)showWithTitle:(NSString *)title
           dataSource:(NSArray<NSString *> *)dataSource
                value:(NSString *)value
           completion:(void(^)(NSInteger selectedIndex, NSString *selectedValue))completion;
@end
