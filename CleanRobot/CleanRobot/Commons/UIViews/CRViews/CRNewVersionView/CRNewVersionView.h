//
//  CRNewVersionView.h
//  CleanRobot
//
//  Created by weaponChen on 2026/3/4.
//

#import <UIKit/UIKit.h>

typedef void(^CRNewVersionViewUpdateAction)(void);

@interface CRNewVersionView : UIView
/// 创建弹窗
/// @param data  版本信息数据
+ (void)showWithData:(NSDictionary *)data update:(CRNewVersionViewUpdateAction)updateAction;

@end
