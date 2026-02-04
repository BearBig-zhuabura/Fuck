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
+ (void)doResetPasswordWithParameters:(id)parameters result:(void (^)(NSString * _Nonnull))result;


///蓝牙设备绑定状态查询
+ (void)doGetQueryDeviceBindingStatusWithParameters:(id)parameters result:(void (^)(NSString * _Nonnull))result;

///绑定蓝牙设备
+ (void)doBindBluetoothDeviceWithParameters:(id)parameters result:(void (^)(NSString * _Nonnull))result;

@end

NS_ASSUME_NONNULL_END
