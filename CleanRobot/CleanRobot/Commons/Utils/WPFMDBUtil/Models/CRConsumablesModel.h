//
//  CRConsumablesModel.h
//  CleanRobot
//
//  Created by YJKJ on 2026/3/9.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CRConsumablesModel : NSObject
/// 耗材关联设备id
@property (nonatomic, copy) NSString *deviceId;
/// 设备SN码
@property (nonatomic, copy) NSString *deviceSN;
/// 耗材名称
@property (nonatomic, copy) NSString *consumablesName;
/// 耗材图片
@property (nonatomic, copy) NSString *consumablesImage;
/// 耗材id
@property (nonatomic, copy) NSString *consumablesId;
/// 耗材SN码
@property (nonatomic, copy) NSString *consumablesSN;
/// 耗材类型
@property (nonatomic, copy) NSString *consumablesType;
/// 状态
@property (nonatomic, assign) NSInteger status;
/// 上次更换时间
@property (nonatomic, copy) NSString *lastReplacementTime;
/// 下次更换时间
@property (nonatomic, copy) NSString *nextReplacementTime;
/// 更新时间
@property (nonatomic, copy) NSString *updateTime;

/// 将模型转为字典（用于数据库存储）
- (NSDictionary *)toDictionary;
@end

NS_ASSUME_NONNULL_END
