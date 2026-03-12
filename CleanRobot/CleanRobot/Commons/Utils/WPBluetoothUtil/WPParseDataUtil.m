//
//  WPParseDataUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/31.
//

#import "WPParseDataUtil.h"

@implementation WPParseDataUtil

#pragma mark - Public Methods
///打包配网数据包
+ (NSData *)packNetworkPduWithJson:(NSString *)json
                            opcode:(uint8_t)opcode
                   identification:(uint8_t)identification {
    return [self createNetworkRequestWithJson:json
                                       opcode:opcode
                              identification:identification];
}


///打包普通模式数据包
+ (NSData *)packTransPduForRequestWithJson:(NSString *)json
                                    opcode:(uint8_t)opcode
                           identification:(uint8_t)identification
{
    return [self createPackTransPduForRequestWithJson:json
                                        opcode:opcode
                               identification:identification];
}


///处理16进制数据
+ (NSString *)bytesToHex:(NSData *)data
{
    if (!data || data.length == 0) {
        return @"";
    }

    NSMutableString *hexString = [NSMutableString stringWithCapacity:data.length * 2];
    const unsigned char *bytes = data.bytes;

    for (NSUInteger i = 0; i < data.length; i++) {
        [hexString appendFormat:@"%02x", bytes[i]];
    }

    return [hexString stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
}

#pragma mark - Private Methods
///配网模式下创建数据包
+ (NSData *)createNetworkRequestWithJson:(NSString *)json
                                   opcode:(uint8_t)opcode
                          identification:(uint8_t)identification {
    if (!json) {
        json = @"";
    }
    
    // 将JSON字符串转为UTF8字节数据
    NSData *data = [json dataUsingEncoding:NSUTF8StringEncoding];
    NSUInteger dataLength = data.length;
    
    // 计算总长度: 1+2+1+1+5+2+dataLength+1+1
    NSUInteger totalLength = 1 + 2 + 1 + 1 + 5 + 2 + dataLength + 1 + 1;
    NSMutableData *pduData = [NSMutableData dataWithLength:totalLength];
    uint8_t *pduBytes = (uint8_t *)pduData.mutableBytes;
    NSUInteger index = 0;
    
    // 填充GATTPdu结构
    pduBytes[index++] = 0xC0;          // type
    pduBytes[index++] = 0x00;          // unknown1[0]
    pduBytes[index++] = 0x00;          // unknown1[1]
    pduBytes[index++] = opcode;        // opcode
    pduBytes[index++] = identification;// identification
    
    // unknown2[5] - 5个字节的0x00
    for (int i = 0; i < 5; i++) {
        pduBytes[index++] = 0x00;
    }
    
    // 长度字段（大端序）
    pduBytes[index++] = (uint8_t)((dataLength >> 8) & 0xFF); // 高字节
    pduBytes[index++] = (uint8_t)(dataLength & 0xFF);        // 低字节
    
    // 填充数据内容
    memcpy(pduBytes + index, data.bytes, dataLength);
    index += dataLength;
    
    // 计算并填充校验和
    uint8_t checksum = [self calculateChecksumWithBytes:pduBytes start:0 end:index];
    pduBytes[index++] = checksum ^ 0xFF;
    
    // 结束符
    pduBytes[index] = 0xC0;
    
    return pduData;
}

+ (uint8_t)calculateChecksumWithBytes:(uint8_t *)bytes start:(NSUInteger)start end:(NSUInteger)end {
    uint32_t sum = 0;
    
    for (NSUInteger i = start; i < end; i++) {
        sum = (sum + (bytes[i] & 0xFF)) & 0xFF;
    }
    
    return (uint8_t)((sum + 0x80) & 0xFF);
}


///普通模式下创建数据包
+ (NSData *)createPackTransPduForRequestWithJson:(NSString *)json
                                    opcode:(uint8_t)opcode
                           identification:(uint8_t)identification
{
    if (!json) {
        json = @"";
    }
    
    // 将JSON字符串转为UTF8字节数据
    NSData *data = [json dataUsingEncoding:NSUTF8StringEncoding];
    NSUInteger dataLength = data.length;
    
    // 计算总长度: head(1) + len(2) + data + tail(1)
    NSUInteger totalLength = 1 + 2 + dataLength + 1;
    NSMutableData *pduData = [NSMutableData dataWithLength:totalLength];
    uint8_t *pduBytes = (uint8_t *)pduData.mutableBytes;
    NSUInteger index = 0;
    
    // 填充head
    pduBytes[index++] = 0xC0;
    
    // 填充长度字段（大端序）
    pduBytes[index++] = (uint8_t)((dataLength >> 8) & 0xFF); // 高字节
    pduBytes[index++] = (uint8_t)(dataLength & 0xFF);        // 低字节
    
    // 填充数据内容
    memcpy(pduBytes + index, data.bytes, dataLength);
    index += dataLength;
    
    // 填充结束符
    pduBytes[index] = 0xC0;
    
    return pduData;
}



/// 将JSON字符串转为NSDictionary字典对象
+ (NSDictionary *)convertJsonStringToDictionary:(NSString *)jsonString
{
    // 空值校验：避免传入nil或空字符串导致崩溃
    if (jsonString == nil || [jsonString isEqualToString:@""]) {
        WPLog(@"JSON字符串为空，转换失败");
        return nil;
    }
    
    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    if (jsonData == nil) {
        WPLog(@"字符串转二进制数据失败");
        return nil;
    }
    
    NSError *error = nil;
    id jsonObject = [NSJSONSerialization JSONObjectWithData:jsonData
                                                    options:NSJSONReadingMutableContainers  // 可选：返回可变容器（NSMutableDictionary/NSMutableArray）
                                                      error:&error];
    
    if (error) {
        WPLog(@"JSON解析失败：%@", error.localizedDescription);
        return nil;
    }
    if (![jsonObject isKindOfClass:[NSDictionary class]]) {
        WPLog(@"JSON字符串解析结果不是字典（可能是数组），转换失败");
        return nil;
    }
    
    return (NSDictionary *)jsonObject;
}


///解析设备心跳数据
+ (NSDictionary *)parseDeviceHeartDataWithValueArray:(NSArray<NSNumber *> *)valueArray
{
    // 1. 校验数组长度：协议要求必须是22字节数据，否则返回错误信息
    if (valueArray.count != 22) {
        WPLog(@"数据长度不足22，数据无效");
        return @{};
    }
    
    // 初始化可变字典存储解析结果
    NSMutableDictionary *baseDict = [NSMutableDictionary dictionary];
        
    // 2. 字节0：通知标志位（Notification Flag）
    uint8_t notificationFlag = (uint8_t)[valueArray[0] integerValue];
    baseDict[@"notification_flag"] = @(notificationFlag);
    
    // 3. 字节1：按键信号（Button Signal）
    // 协议定义：0-正常开机, 1-关机
    uint8_t buttonSignal = (uint8_t)[valueArray[1] integerValue];
    NSString *buttonSignalDesc = (buttonSignal == 0) ? @"Normal power on" :
                                (buttonSignal == 1) ? @"Power off" :
                                [NSString stringWithFormat:@"Unknown(%hhu)", buttonSignal];
    baseDict[@"button_signal"] = @{
        @"value": @(buttonSignal),
        @"description": buttonSignalDesc
    };
    
    // 4. 字节2-8：保留字段（Reserved Field 7 bytes）
    NSArray *reservedBytes2_8 = [valueArray subarrayWithRange:NSMakeRange(2, 7)];
    baseDict[@"reserved_bytes_2_to_8"] = reservedBytes2_8;
    
    // 5. 字节9：电池电量 + 充电状态
    // 位结构：最高位=充电状态(1bit)，低7位=电池电量(0-100)
    uint8_t batteryRaw = (uint8_t)[valueArray[9] integerValue];
    uint8_t batteryValue = batteryRaw & 0x7F;          // 低7位：电池电量（0-100）
    uint8_t chargingState = (batteryRaw >> 7) & 0x01;  // 最高位：充电状态（0-未充电，1-充电中）
    baseDict[@"battery_info"] = @{
        @"battery_value_percent": @(batteryValue),     // 电池电量百分比
        @"charging_state": @{
            @"value": @(chargingState),
            @"description": chargingState ? @"Charging" : @"Not charging"
        },
        @"raw_byte_9": @(batteryRaw)
    };
    
    // 6. 字节10：WiFi信号强度（WiFi RSSI）
    // 协议定义：int8_t类型，取值范围0-3
    int8_t wifiRssi = (int8_t)[valueArray[10] integerValue];
    baseDict[@"wifi_rssi"] = @{
        @"value": @(wifiRssi),
        @"description": [NSString stringWithFormat:@"Signal level %d", wifiRssi]
    };
    
    // 7. 字节11-12：剩余工作时间（Remaining Working Time）
    // uint16_t类型，小端序解析（低字节在前，高字节在后）
    uint8_t timeLowByte = (uint8_t)[valueArray[11] integerValue];
    uint8_t timeHighByte = (uint8_t)[valueArray[12] integerValue];
    uint16_t remainWorkingTime = (uint16_t)((timeHighByte << 8) | timeLowByte);
    baseDict[@"remain_working_time_mins"] = @{
        @"value": @(remainWorkingTime),                // 剩余分钟数
        @"raw_bytes_11_12": @[valueArray[11], valueArray[12]]
    };
    
    // 8. 字节13：任务ID + 清洁模式
    // 位结构：低4位=任务ID，高4位=清洁模式
    uint8_t taskCleanRaw = (uint8_t)[valueArray[13] integerValue];
    uint8_t taskId = taskCleanRaw & 0x0F;              // 低4位：任务ID
    uint8_t cleanMode = (taskCleanRaw >> 4) & 0x0F;    // 高4位：清洁模式
    baseDict[@"task_and_clean_mode"] = @{
        @"task_id": @(taskId),
        @"clean_mode": @(cleanMode),
        @"raw_byte_13": @(taskCleanRaw)
    };
    
    // 9. 字节14：OTA进度 + OTA升级状态
    // 位结构：最高位=升级状态(1bit)，低7位=进度(0-100)
    uint8_t otaRaw = (uint8_t)[valueArray[14] integerValue];
    uint8_t otaProgress = otaRaw & 0x7F;               // 低7位：OTA进度
    uint8_t otaUpgrading = (otaRaw >> 7) & 0x01;       // 最高位：升级状态（0-未升级，1-升级中）
    baseDict[@"ota_info"] = @{
        @"ota_progress_percent": @(otaProgress),
        @"ota_upgrading": @{
            @"value": @(otaUpgrading),
            @"description": otaUpgrading ? @"Upgrading" : @"Not upgrading"
        },
        @"raw_byte_14": @(otaRaw)
    };
    
    // 10. 字节15：配网配置丢失标志（Pair Net Config Lost）
    uint8_t pairNetConfigLost = (uint8_t)[valueArray[15] integerValue];
    baseDict[@"pair_net_config_lost"] = @{
        @"value": @(pairNetConfigLost),
        @"description": pairNetConfigLost ? @"Config lost" : @"Config normal"
    };
    
    // 11. 字节16：设备锁定状态（Device Locked）
    uint8_t deviceLocked = (uint8_t)[valueArray[16] integerValue];
    baseDict[@"device_locked"] = @{
        @"value": @(deviceLocked),
        @"description": deviceLocked ? @"Locked" : @"Unlocked"
    };
    
    // 12. 字节17-18：网格X坐标（Grid X）
    // uint16_t类型，小端序解析
    uint8_t xLowByte = (uint8_t)[valueArray[17] integerValue];
    uint8_t xHighByte = (uint8_t)[valueArray[18] integerValue];
    uint16_t gridX = (uint16_t)((xHighByte << 8) | xLowByte);
    baseDict[@"grid_x"] = @{
        @"value": @(gridX),
        @"raw_bytes_17_18": @[valueArray[17], valueArray[18]]
    };
    
    // 13. 字节19-20：网格Y坐标（Grid Y）
    // uint16_t类型，小端序解析
    uint8_t yLowByte = (uint8_t)[valueArray[19] integerValue];
    uint8_t yHighByte = (uint8_t)[valueArray[20] integerValue];
    uint16_t gridY = (uint16_t)((yHighByte << 8) | yLowByte);
    baseDict[@"grid_y"] = @{
        @"value": @(gridY),
        @"raw_bytes_19_20": @[valueArray[19], valueArray[20]]
    };
    
    // 14. 字节21：保留字段（Reserved 1 byte）
    uint8_t reservedByte21 = (uint8_t)[valueArray[21] integerValue];
    baseDict[@"reserved_byte_21"] = @(reservedByte21);
    
    return baseDict;
}


@end
