//
//  WPParseDataUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/31.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface WPParseDataUtil : NSObject

/// 打包网络PDU数据包
/// @param json JSON字符串
/// @param opcode 操作码
/// @param identification 标识位
+ (NSData *)packNetworkPduWithJson:(NSString *)json
                            opcode:(uint8_t)opcode
                   identification:(uint8_t)identification;


/// 打包创建普通模式TransPdu格式数据包
/// @param json JSON字符串
/// @param opcode 操作码
/// @param identification 标识位
+ (NSData *)packTransPduForRequestWithJson:(NSString *)json
                                    opcode:(uint8_t)opcode
                           identification:(uint8_t)identification;


/// 将字节数据转换为十六进制字符串（调试用）
/// @param data 二进制数据
+ (NSString *)bytesToHex:(NSData *)data;

/// 创建断开连接请求的JSON字符串
+ (NSString *)createDisconnectRequest;

@end

NS_ASSUME_NONNULL_END
