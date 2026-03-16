//
//  WPParseDataUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/31.
//

#import <Foundation/Foundation.h>
#import <CoreBluetooth/CoreBluetooth.h>
NS_ASSUME_NONNULL_BEGIN

@interface WPParseDataUtil : NSObject

///解析扫描到的蓝牙设备advertisementData 里面的信息
///advertisementData 数据
+ (NSDictionary<CBUUID *, NSData *> *)parseServiceDataFromAdvertisementData:(NSDictionary<NSString *, id> *)advertisementData;

/**
 将MAC特征码格式化为标准MAC地址（如10000054 → 10:00:00:54）
 @param macCode 原始特征码
 @return 标准格式MAC地址
 */
+ (NSString *)formatMacCodeToStandard:(NSString *)macCode;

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


/// 将字节数据转换为十六进制字符串
/// @param data 二进制数据
+ (NSString *)bytesToHex:(NSData *)data;

/// 将十六进制字符串转换为NSdata
/// @param hexString 十六进制字符串
+ (NSData *)dataFromHexString:(NSString *)hexString;

/// 解析配网模式下设备返回的数据
/// @param data 二进制数据
+ (NSData *)extractValidJsonDataFromRawData:(NSData *)data;

/// 将JSON字符串转为NSDictionary字典对象
/// @param jsonString 待转换的JSON字符串（nil/空字符串会返回nil）
/// @return 转换后的字典，转换失败返回nil
+ (NSDictionary *)convertJsonStringToDictionary:(NSString *)jsonString;

/// 解析topic里面的设备id
/// @param path 待解析的路径字符串（如@"/status/10000052/AAAA0004/cn/"）
/// @return 提取的数字字符串（如@"10000052"），失败返回nil
+ (NSString *)extractNumberFromPath:(NSString *)path;

/// 解析设备心跳数据
/// @param input 输入的数据，蓝牙模式是NSData  mqtt是10进制数组
+ (NSDictionary *)parseDeviceHeartDataWithInputData:(id)input;


/// 将设备清洁偏好设置解析数据转成可识别的数据
/// rawJson 解析到的偏好设置json数据
/*
{
    0 = 2;
    1 = 1;
    2 = 2;
    3 = 2;
    4 = 1;
    5 = 15;
    6 =     (
        2,
        2
    );
    code = 0;
    id = "-159336102";
}
 */

+ (NSDictionary *)parseCleanPreDataFromRawJson:(NSDictionary *)rawJson;


@end

NS_ASSUME_NONNULL_END
