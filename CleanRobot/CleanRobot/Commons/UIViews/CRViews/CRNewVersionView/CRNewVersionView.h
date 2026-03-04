//
//  CRNewVersionView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/3/4.
//

#import <UIKit/UIKit.h>

@interface CRNewVersionView : UIView
/// 快速创建弹窗
/// @param data  版本信息数据
+ (void)showWithData:(NSDictionary *)data;

@end
