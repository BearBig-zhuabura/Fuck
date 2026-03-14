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
@property (nonatomic, copy) NSString *deviceName;
/// 设备图片
@property (nonatomic, copy) NSString *deviceImage;
/// MAC地址
@property (nonatomic, copy) NSString *deviceMacAddress;
/// 设备SN码
@property (nonatomic, copy) NSString *deviceSN;
/// DID
@property (nonatomic, copy) NSString *deviceId;
/// MQTT地址
@property (nonatomic, copy) NSString *mqttUrl;
/// wifi名称
@property (nonatomic, copy) NSString *wifiName;
/// wifi rssi 强度 0-3
@property (nonatomic, assign) NSInteger wifiRssi;
/// 是否在线（如：0-正常开机 1-关机）
@property (nonatomic, assign) NSInteger onlineStatus;
/// 通知标志（如：0-正常开机 1-关机）
@property (nonatomic, assign) NSInteger notificationFlag;
/// 电量（0-100）
@property (nonatomic, assign) NSInteger battery;
/// 设备类型
@property (nonatomic, assign) NSInteger deviceType;
/// 设备状态（如：0-关机 1-待机  2 水下运行 3水下通讯 4 低电量 5充电中 6 升级中 7已锁定）
@property (nonatomic, assign) NSInteger status;
/// 设备模式（如：0-Standard Mode  1-Floor Mode  2-Wall Mode  3-Waterline Mode  5-Max+ Mode）
@property (nonatomic, assign) NSInteger mode;
/// 清洁模式（如：0-ECO  1-NORMAL  2-DEEP）
@property (nonatomic, assign) NSInteger cleanMode;
///出水点(x,y)
@property (nonatomic, copy) NSString *outletPoints;
///等待时间
@property (nonatomic, copy) NSString *waitTime;
///运行时间
@property (nonatomic, copy) NSString *runTime;
///运行面积
@property (nonatomic, assign) CGFloat runArea;
///硬件版本
@property (nonatomic, copy) NSString *hardwareVersion;
///主版本
@property (nonatomic, copy) NSString *version;
///用户code
@property (nonatomic, copy) NSString *userCode;
/// 最后更新时间（用于排查数据）
@property (nonatomic, copy) NSString *updateTime;

/// 将模型转为字典（用于数据库存储）
- (NSDictionary *)toDictionary;

@end

NS_ASSUME_NONNULL_END
