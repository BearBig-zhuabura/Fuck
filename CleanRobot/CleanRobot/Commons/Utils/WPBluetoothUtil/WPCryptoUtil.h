//
//  WPCryptoUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/31.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 密钥对模型
@interface WPCryptoKeyPair : NSObject
/// 公钥（二进制数据）
@property (nonatomic, strong, readonly) NSData *publicKey;
/// 私钥（二进制数据）
@property (nonatomic, strong, readonly) NSData *privateKey;

/// 初始化密钥对
/// @param publicKey 公钥二进制数据
/// @param privateKey 私钥二进制数据
- (instancetype)initWithPublicKey:(NSData *)publicKey privateKey:(NSData *)privateKey;

@end

/// X25519加密工具类
@interface WPCryptoUtil : NSObject

/// 生成X25519公私钥对
/// @return 密钥对模型，失败返回nil
+ (WPCryptoKeyPair * _Nullable)generateKeyPair;

/// 计算X25519共享密钥
/// @param privateKey 本地私钥（二进制）
/// @param publicKey 对方公钥（二进制）
/// @return 共享密钥（二进制），失败返回nil
+ (NSData * _Nullable)computeSharedSecretWithPrivateKey:(NSData *)privateKey publicKey:(NSData *)publicKey;

@end

NS_ASSUME_NONNULL_END
