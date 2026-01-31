//
//  WPAESUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/21.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface WPAESUtil : NSObject
///常规固定key iv
+ (NSString *)encryptPlainString:(NSString *)plainStr;
+ (NSString *)decryptSecretString:(NSString *)secretStr;

///常规AES CBC-PKCS7Padding  加解密
+ (NSString *)encryptCommonWithPlainString:(NSString *)plainStr withKey:(NSString *)key;
+ (NSString *)decryptCommonWithSecretString:(NSString *)secretStr withKey:(NSString *)key;

///data数据加解密
+ (NSString *)encryptPlainData:(NSData *)plainData withKey:(NSString *)key;
+ (NSString *)decryptSecretData:(NSData *)secretData withKey:(NSString *)key;
@end

NS_ASSUME_NONNULL_END
