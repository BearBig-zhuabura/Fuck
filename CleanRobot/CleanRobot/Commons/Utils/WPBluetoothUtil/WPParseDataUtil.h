//
//  WPParseDataUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/31.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface WPParseDataUtil : NSObject

/// 小端NSData转整数
+ (NSInteger)transLittleEndianDataToInteger:(NSData *)data;

/// 大端NSData转整数
+ (NSInteger)convertDataToInteger:(NSData *)data;

/// NSData 转十六进制字符串
+ (NSString *)transDataToHexString:(NSData *)data;

/// 十六进制字符串转 NSData
+ (NSData *)transToDataWithString:(NSString *)hexString;

/// 十六进制字符串倒序排列
+ (NSString *)invertedOrderWithStr:(NSString *)str;

/// 十六进制字符串转十进制整数
+ (NSInteger)convertToDecimalFromHex:(NSString *)hexString;

/// 格式化为 "aa bb cc dd"
+ (NSString *)describeBlankFormatWithString:(NSString *)dataString;

/// 格式化为 "0xaa, 0xbb, 0xcc, 0xdd"
+ (NSString *)describeBytesFormatWithString:(NSString *)dataString;

/// 字节序转换：小端 <-> 大端
+ (NSData *)convertNSData:(NSData *)source;

/// 将字符串按大端字节序排列（默认倒序）
+ (NSString *)transString2BigMode:(NSString *)string;

/// 字节异或校验值（返回字符串）
+ (NSString *)xorWithDataString:(NSString *)dataString;

/// 比较 NSData 异或校验结果是否为某个值
+ (BOOL)compareImageData:(NSData *)imageData withXORValue:(NSInteger)xorValue;

/// 安全截取NSData（越界不会崩溃）
+ (NSData *)subMyData:(NSData *)data range:(NSRange)range;

/// 长度交换：16位数（用于字节反转）
+ (UInt16)numswap:(int)len;


/// 打包网络PDU数据包
/// @param json JSON字符串
/// @param opcode 操作码
/// @param identification 标识位
+ (NSData *)packNetworkPduWithJson:(NSString *)json
                            opcode:(uint8_t)opcode
                   identification:(uint8_t)identification;

/// 将字节数据转换为十六进制字符串（调试用）
/// @param data 二进制数据
+ (NSString *)bytesToHex:(NSData *)data;

/// 创建断开连接请求的JSON字符串
+ (NSString *)createDisconnectRequest;

/// 打包TransPdu格式数据包（默认identification为0x01）
/// @param json JSON字符串
/// @param opcode 操作码
+ (NSData *)packTransPduForRequestWithJson:(NSString *)json
                                    opcode:(uint8_t)opcode;

/// 打包TransPdu格式数据包
/// @param json JSON字符串
/// @param opcode 操作码
/// @param identification 标识位
+ (NSData *)packTransPduForRequestWithJson:(NSString *)json
                                    opcode:(uint8_t)opcode
                           identification:(uint8_t)identification;

@end

NS_ASSUME_NONNULL_END
