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



#pragma mark - 新增方法

/// AES加密数据（CBC模式，PKCS7Padding）
/// @param plainData 明文数据
/// @param key 加密密钥（16/24/32字节）
/// @param iv 初始化向量（16字节）
/// @return 加密后的数据，失败返回nil
+ (NSData * _Nullable)encryptData:(NSData *)plainData
                          withKey:(NSData *)key
                             withIV:(NSData *)iv;

/// AES解密数据（CBC模式，PKCS7Padding）
/// @param cipherData 加密数据
/// @param key 解密密钥（16/24/32字节）
/// @param iv 初始化向量（16字节）
/// @return 解密后的数据，失败返回nil
+ (NSData * _Nullable)decryptData:(NSData *)cipherData
                          withKey:(NSData *)key
                             withIV:(NSData *)iv;

/// 生成初始化向量
/// @param deviceId 设备ID
/// @param ivs 偏移量
/// @return 16字节的初始化向量
+ (NSData *)generateIVWithDeviceId:(NSString *)deviceId ivs:(NSString*)ivs;

/// AES加密字符串（返回Base64编码）
/// @param plainString 明文字符串
/// @param key 加密密钥（16/24/32字节）
/// @param iv 初始化向量（16字节）
/// @return Base64编码的加密字符串，失败返回nil
+ (NSString * _Nullable)encryptString:(NSString *)plainString
                             withKey:(NSData *)key
                                withIV:(NSData *)iv;

/// AES解密字符串（输入Base64编码）
/// @param cipherString Base64编码的加密字符串
/// @param key 解密密钥（16/24/32字节）
/// @param iv 初始化向量（16字节）
/// @return 解密后的字符串，失败返回nil
+ (NSString * _Nullable)decryptString:(NSString *)cipherString
                             withKey:(NSData *)key
                                withIV:(NSData *)iv;

@end

NS_ASSUME_NONNULL_END
