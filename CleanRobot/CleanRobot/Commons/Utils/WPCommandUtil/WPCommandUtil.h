//
//  WPCommandUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/3/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^WPSendCommandCallBack)(NSDictionary *result);

@interface WPCommandUtil : NSObject

///断开连接蓝牙
+ (void)disconnectBluetooth;

///发送获取设备基本信息
/// deviceId 设备id
+ (void)getDeviceBaseInfoWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result;

///发送获取设备清洁偏好指令
/// deviceId 设备id
+ (void)getDeviceCleanPreWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result;

///发送蓝牙获取地图信息指令
+ (void)getMapDataWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result;

///发送切换清洁模式指令
/// deviceId 设备id
/// mode 清洁模式
/// cleanMode 清洁强度
+ (void)switchModeWithDeviceId:(NSString*)deviceId mode:(NSInteger)mode cleanMode:(NSInteger)cleanMode result:(WPSendCommandCallBack)result;

///发送OTA升级指令
/// deviceId 设备id
/// version 版本
/// downLoadUrl 下载地址
/// md5Hash md5哈希
+ (void)otaUpdateWithDeviceId:(NSString*)deviceId version:(NSString*)version downLoadUrl:(NSString*)downLoadUrl md5Hash:(NSString*)md5Hash result:(WPSendCommandCallBack)result;

///发送查询所有耐久以及更换时间指令
/// deviceId 设备id
+ (void)getWasteWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result;

///发送重置滚刷耐久和当前更换时间指令
/// deviceId 设备id
+ (void)resetBrushWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result;

///发送重置超细滤网耐久和当前更换时间指令
/// deviceId 设备id
+ (void)resetFilterWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result;

///发送重置履带耐久和当前更换时间指令
/// deviceId 设备id
+ (void)resetTreadWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result;

///发送查询清洁日志指令
/// deviceId 设备id
/// page 分页
+ (void)getCleanLogWithDeviceId:(NSString*)deviceId page:(NSInteger)page result:(WPSendCommandCallBack)result;

///发送查询清洁日志详情指令
/// deviceId 设备id
/// taskId 任务id
+ (void)getCleanLogDetailWithDeviceId:(NSString*)deviceId taskId:(NSString*)taskId result:(WPSendCommandCallBack)result;

@end

NS_ASSUME_NONNULL_END
