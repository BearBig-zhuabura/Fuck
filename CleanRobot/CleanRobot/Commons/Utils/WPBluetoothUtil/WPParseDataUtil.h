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


/// 将JSON字符串转为NSDictionary字典对象
/// @param jsonString 待转换的JSON字符串（nil/空字符串会返回nil）
/// @return 转换后的字典，转换失败返回nil
+ (NSDictionary *)convertJsonStringToDictionary:(NSString *)jsonString;

/// 解析设备心跳数据
/// @param valueArray 收到的二进制数据数组（必须包含22个NSNumber元素）
+ (NSDictionary *)parseDeviceHeartDataWithValueArray:(NSArray<NSNumber *> *)valueArray;

@end

NS_ASSUME_NONNULL_END
