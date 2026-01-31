//
//  CRLoginAndRegisterApi.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/23.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CRLoginAndRegisterApiManager : NSObject

///用户注册
///parameters  参数
///result 回调
+ (void)doRegisterBySMSEmailCodeWithParameters:(id)parameters result:(void(^)(NSString*resultCode))result;

///用户邮箱密码登录
///parameters  参数
///result 回调
+ (void)doLoginBySMSEmailPasswordWithParameters:(id)parameters result:(void(^)(NSDictionary *data, NSString*resultCode))result;

///用户邮箱验证码登录
///parameters  参数
///result 回调 
+ (void)doLoginBySMSEmailCodeWithParameters:(id)parameters result:(void(^)(NSDictionary *data, NSString*resultCode))result;
@end

NS_ASSUME_NONNULL_END
