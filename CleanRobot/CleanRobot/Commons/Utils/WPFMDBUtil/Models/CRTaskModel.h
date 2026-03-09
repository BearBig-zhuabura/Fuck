//
//  CRTaskModel.h
//  CleanRobot
//
//  Created by YJKJ on 2026/3/9.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CRTaskModel : NSObject
/// 设备名称
@property (nonatomic, copy) NSString *deviceName;
/// 设备id
@property (nonatomic, copy) NSString *deviceId;
/// 设备SN码
@property (nonatomic, copy) NSString *deviceSN;
/// 设备模式
@property (nonatomic, assign) NSInteger deviceMode;
/// 设备模式名称
@property (nonatomic, copy) NSString *deviceModeName;
/// 设备清洁模式
@property (nonatomic, assign) NSInteger deviceCleanMode;
/// 设备清洁模式名称
@property (nonatomic, copy) NSString *deviceCleanModeName;
/// 任务名称
@property (nonatomic, copy) NSString *taskName;
/// 任务ID 主键
@property (nonatomic, copy) NSString *taskId;
/// 任务时间
@property (nonatomic, copy) NSString *taskTime;
/// 任务状态
@property (nonatomic, assign) NSInteger taskStatus;
/// 更新时间
@property (nonatomic, copy) NSString *updateTime;

/// 将模型转为字典（用于数据库存储）
- (NSDictionary *)toDictionary;
@end

NS_ASSUME_NONNULL_END
