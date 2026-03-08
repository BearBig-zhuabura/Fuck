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
/// MAC地址
@property (nonatomic, copy) NSString *macAddress;
/// 设备SN码（唯一标识，作为主键）
@property (nonatomic, copy) NSString *sn;
/// MQTT地址
@property (nonatomic, copy) NSString *mqttUrl;
/// DID
@property (nonatomic, copy) NSString *did;
/// wifi名称
@property (nonatomic, copy) NSString *wifiName;
/// 是否在线（如：0-不在线 1-在线）
@property (nonatomic, assign) NSInteger onlineStatus;
/// 电量（0-100）
@property (nonatomic, assign) NSInteger battery;
/// 设备类型
@property (nonatomic, assign) NSInteger deviceType;
/// 设备状态（如：0-未连接 1-已连接 2-异常）
@property (nonatomic, assign) NSInteger status;
/// 设备模式（如：0-Standard Mode  1-Floor Mode  2-Wall Mode  3-Waterline Mode  5-Max+ Mode）
@property (nonatomic, assign) NSInteger mode;
/// 清洁模式（如：0-ECO  1-Normal  2-Turbo）
@property (nonatomic, assign) NSInteger cleanMode;
///(x,y)
@property (nonatomic, copy) NSString *outletPoints;
///等待时间
@property (nonatomic, copy) NSString *waitTime;
///运行时间
@property (nonatomic, copy) NSString *runTime;
///运行面积
@property (nonatomic, copy) NSString *runArea;
///硬件版本
@property (nonatomic, copy) NSString *hardwareVersion;
/// 最后更新时间（用于排查数据）
@property (nonatomic, copy) NSString *updateTime;

/// 将模型转为字典（用于数据库存储）
- (NSDictionary *)toDictionary;

/// 从字典初始化模型
+ (instancetype)deviceWithDictionary:(NSDictionary *)dict;
@end

NS_ASSUME_NONNULL_END
