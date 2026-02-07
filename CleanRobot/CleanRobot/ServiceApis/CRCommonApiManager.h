//
//  CRCommonApiManager.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/23.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CRCommonApiManager : NSObject


///获取国家/地区
+ (void)doGetCountrySelectListWithResult:(void(^)(NSDictionary*data, NSString *resultCode))result;


///发送邮箱验证码
///parameters  参数
///邮件类型 0登录 1注册 2重置密码
///result 回调
+ (void)doGetSendEmailCodeWithParameters:(id)parameters result:(void(^)(NSString *resultCode))result;

///验证验证码
+ (void)doGetValidateEmailVerificationCodeWithParameters:(id)parameters result:(void(^)(NSString *resultCode))result;


///上传文件
+ (void)doUploadFileWithParameters:(id)parameters images:(NSArray <UIImage*>*)images videos:(NSArray *)videos fileName:(NSString *)fileName result:(void (^)(NSDictionary*data,NSString * resultCode))result;

@end

NS_ASSUME_NONNULL_END
