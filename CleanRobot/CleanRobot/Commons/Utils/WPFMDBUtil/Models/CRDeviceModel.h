//
//  CRDeviceModel.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/10.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CRDeviceModel : NSObject
/// 设备名称
@property (nonatomic, copy) NSString *name;
/// 设备SN码（唯一标识，作为主键）
@property (nonatomic, copy) NSString *sn;
/// MAC地址
@property (nonatomic, copy) NSString *macAddress;
/// DID
@property (nonatomic, copy) NSString *did;
/// 电量（0-100）
@property (nonatomic, assign) NSInteger battery;
/// 设备状态（如：0-未连接 1-已连接 2-异常）
@property (nonatomic, assign) NSInteger status;
/// 设备模式（如：0-普通模式 1-省电模式）
@property (nonatomic, assign) NSInteger mode;
/// 最后更新时间（用于排查数据）
@property (nonatomic, copy) NSString *updateTime;

/// 将模型转为字典（用于数据库存储）
- (NSDictionary *)toDictionary;

/// 从字典初始化模型
+ (instancetype)deviceWithDictionary:(NSDictionary *)dict;
@end

NS_ASSUME_NONNULL_END
