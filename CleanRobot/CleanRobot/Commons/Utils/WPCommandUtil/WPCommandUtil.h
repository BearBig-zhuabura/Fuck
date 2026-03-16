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


///蓝牙获取设备清洁偏好获取
+ (void)getDeviceCleanPreWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result;


///蓝牙获取地图信息
+ (void)getMapDataWithResult:(WPSendCommandCallBack)result;

///发送切换清洁模式指令
+ (void)switchModeWithDeviceId:(NSString*)deviceId mode:(NSInteger)mode cleanMode:(NSInteger)cleanMode result:(WPSendCommandCallBack)result;

///发送OTA升级指令
+ (void)otaUpdateWithDeviceId:(NSString*)deviceId version:(NSString*)version downLoadUrl:(NSString*)downLoadUrl md5Hash:(NSString*)md5Hash result:(WPSendCommandCallBack)result;

@end

NS_ASSUME_NONNULL_END
