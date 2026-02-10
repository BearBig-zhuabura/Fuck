//
//  WPFMDBUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/10.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
@class CRDeviceModel;
@interface WPFMDBUtil : NSObject
/// 单例实例
+ (instancetype)sharedManager;

/// 初始化数据库（创建表）
- (void)initDatabase;

/// 记录最新设备数据（蓝牙200ms推送数据时调用，仅存内存）
- (void)recordLatestDeviceData:(CRDeviceModel *)device;

/// 手动触发一次数据库更新（App退出/设备断开时调用）
- (void)manualUpdateDeviceToDB;

/// 获取所有已存储的设备列表
- (NSArray<CRDeviceModel *> *)getAllDevices;

/// 根据SN获取单个设备
- (CRDeviceModel *)getDeviceWithSN:(NSString *)sn;

/// 删除指定SN的设备
- (void)deleteDeviceWithSN:(NSString *)sn;

/// 清空所有设备数据
- (void)clearAllDevices;
@end

NS_ASSUME_NONNULL_END
