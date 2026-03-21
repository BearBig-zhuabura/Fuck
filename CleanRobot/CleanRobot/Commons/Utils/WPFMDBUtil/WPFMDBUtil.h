//
//  WPFMDBUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/10.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
@class CRDeviceModel, CRConsumablesModel, CRAccessoriesModel, CRTaskModel;

@interface WPFMDBUtil : NSObject
/// 单例实例
+ (instancetype)sharedManager;

/// 初始化数据库（创建表）
- (void)initDatabase;

#pragma mark - 设备相关操作

///设备基本信息
- (void)deviceInfoToModelWithData:(NSDictionary*)data deviceId:(NSString*)deviceId;

/// 记录最新设备数据
- (void)recordLatestDeviceData:(CRDeviceModel *)device;

/// 立即数据库更新
- (void)manualUpdateDBDeviceData:(CRDeviceModel *)device;

/// 手动触发一次数据库更新
- (void)manualUpdateDeviceToDB;

/// 获取所有已存储的设备列表
- (NSArray<CRDeviceModel *> *)getAllDevices;

/// 根据id获取单个设备
- (CRDeviceModel *)getDeviceWithId:(NSString *)Id;

/// 删除指定id的设备
- (void)deleteDeviceWithId:(NSString *)Id;

/// 清空所有设备数据
- (void)clearAllDevices;

#pragma mark - 耗材相关操作
/// 新增/更新耗材数据
- (void)saveOrUpdateConsumables:(CRConsumablesModel *)consumables;

/// 根据id获取耗材信息
- (CRConsumablesModel *)getConsumablesWithId:(NSString *)Id;

/// 获取所有耗材列表
- (NSArray<CRConsumablesModel *> *)getAllConsumables;

/// 删除指定id的耗材
- (void)deleteConsumablesWithId:(NSString *)Id;

#pragma mark - 配件相关操作
/// 新增/更新配件数据
- (void)saveOrUpdateAccessories:(CRAccessoriesModel *)accessories;

/// 根据id获取配件信息
- (CRAccessoriesModel *)getAccessoriesWithId:(NSString *)Id;

/// 获取所有配件列表
- (NSArray<CRAccessoriesModel *> *)getAllAccessories;

/// 删除指定id的配件
- (void)deleteAccessoriesWithId:(NSString *)Id;

#pragma mark - 任务相关操作
/// 新增/更新任务数据
- (void)saveOrUpdateTask:(CRTaskModel *)task;

/// 根据任务ID获取任务信息
- (CRTaskModel *)getTaskWithTaskId:(NSString *)taskId;

/// 根据设备id获取任务列表
- (NSArray<CRTaskModel *> *)getTasksWithDeviceId:(NSString *)Id;

/// 获取所有任务列表
- (NSArray<CRTaskModel *> *)getAllTasks;

/// 删除指定任务ID的任务
- (void)deleteTaskWithTaskId:(NSString *)taskId;

@end

NS_ASSUME_NONNULL_END
