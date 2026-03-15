//
//  CRUserApiManager.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/24.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CRUserApiManager : NSObject
///获取登录用户信息
+ (void)doGetMartUserInfoWithResult:(void(^)(NSDictionary*data, NSString *resultCode))result;

///重置密码
+ (void)doResetPasswordWithParameters:(id)parameters result:(void (^)(NSString *resultCode))result;

///更新用户
+ (void)doUpdateUserInfoWithParameters:(id)parameters result:(void (^)(NSString *resultCode))result;

///注销用户账号
+ (void)doGetAccountDeletionWithResult:(void (^)(NSString *resultCode))result;


///蓝牙设备绑定状态查询
+ (void)doGetQueryDeviceBindingStatusWithParameters:(id)parameters result:(void (^)(NSString *resultCode))result;

///绑定蓝牙设备
+ (void)doBindBluetoothDeviceWithParameters:(id)parameters result:(void (^)(NSString * resultCode))result;

///查询当前用户已绑定的蓝牙设备
+ (void)doGetBindListByMartUserIDResult:(void (^)(NSArray *data, NSString * resultCode))result;


///解绑蓝牙设备
+ (void)doUnbindBluetoothDeviceWithParameters:(id)parameters result:(void (^)(NSString * resultCode))result;


///查询当前设备OTA最新更新信息
+ (void)doGetLatestWithParameters:(id)parameters result:(void (^)(NSDictionary *data, NSString * resultCode))result;

///查询当前设备OTA版本列表信息
+ (void)doGetOTAVersionListResult:(void (^)(NSArray *data, NSString * resultCode))result;

@end

NS_ASSUME_NONNULL_END
