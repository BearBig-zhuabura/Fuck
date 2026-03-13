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
+ (NSDictionary *)parseDeviceHeartDataWithInputData:(id)input
{
    // 初始化22字节数组
    uint8_t bytes[22] = {0};
    BOOL dataValid = NO;

    // 处理蓝牙NSData
    if ([input isKindOfClass:[NSData class]]) {
        NSData *nsData = (NSData *)input;
        if (nsData.length == 22) {
            [nsData getBytes:bytes length:22];
            dataValid = YES;
        } else {
            return @{@"error": [NSString stringWithFormat:@"NSData长度错误，协议要求22字节，当前%lu字节", nsData.length]};
        }
    }
    //处理MQTT十进制数组
    else if ([input isKindOfClass:[NSArray class]]) {
        NSArray<NSNumber *> *decimalArray = (NSArray<NSNumber *> *)input;
        if (decimalArray.count == 22) {
            for (int i = 0; i < 22; i++) {
                // 强转uint8_t：MQTT数组元素是0-255
                bytes[i] = (uint8_t)[decimalArray[i] integerValue];
            }
            dataValid = YES;
        } else {
            return @{@"error": [NSString stringWithFormat:@"数组长度错误，协议要求22个元素，当前%lu个", decimalArray.count]};
        }
    } else {
        return @{@"error": [NSString stringWithFormat:@"不支持的输入类型：%@，仅支持NSData/NSArray", [input class]]};
    }

    if (!dataValid) {
        WPLog(@"数据无效");
        return @{};
    }
    
    // 初始化可变字典存储解析结果
    NSMutableDictionary *baseDict = [NSMutableDictionary dictionary];
        
    // 字节0：通知标志位（Notification Flag）
    uint8_t notificationFlag = bytes[0];
    baseDict[@"notification_flag"] = @(notificationFlag);
    
    // 字节1：按键信号（Button Signal）
    // 协议定义：0-正常开机, 1-关机
    uint8_t buttonSignal = bytes[1];
    NSString *buttonSignalDesc = (buttonSignal == 0) ? @"Normal power on" :
                                (buttonSignal == 1) ? @"Power off" :
                                [NSString stringWithFormat:@"Unknown(%hhu)", buttonSignal];
    baseDict[@"button_signal"] = @{
        @"value": @(buttonSignal),
        @"description": buttonSignalDesc
    };
    
    // 字节2-8：保留字段（Reserved Field 7 bytes）
    NSMutableArray *reserved2_8 = [NSMutableArray array];
    for (int i = 2; i <= 8; i++) {
       [reserved2_8 addObject:@(bytes[i])];
    }
    baseDict[@"reserved_bytes_2_to_8"] = reserved2_8;
    
    // 字节9：电池电量 + 充电状态
    // 位结构：最高位=充电状态(1bit)，低7位=电池电量(0-100)
    uint8_t batteryRaw = bytes[9];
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
    
    // 字节10：WiFi信号强度（WiFi RSSI）
    // 协议定义：int8_t类型，取值范围0-3
    int8_t wifiRssi = (int8_t)bytes[10];
    baseDict[@"wifi_rssi"] = @{
        @"value": @(wifiRssi),
        @"description": [NSString stringWithFormat:@"Signal level %d", wifiRssi]
    };
    
    // 字节11-12：剩余工作时间（Remaining Working Time）
    // uint16_t类型，小端序解析（低字节在前，高字节在后）
    uint16_t remainWorkTime = (uint16_t)((bytes[12] << 8) | bytes[11]);
    baseDict[@"remain_working_time_mins"] = @{
        @"value": @(remainWorkTime),                // 剩余分钟数
        @"raw_bytes_11_12": @[@(bytes[11]), @(bytes[12])]
    };
    
    // 字节13：任务ID + 清洁模式
    // 位结构：低4位=任务ID，高4位=清洁模式
    uint8_t taskCleanRaw = bytes[13];
    uint8_t taskId = taskCleanRaw & 0x0F;              // 低4位：任务ID
    uint8_t cleanMode = (taskCleanRaw >> 4) & 0x0F;    // 高4位：清洁模式
    baseDict[@"task_and_clean_mode"] = @{
        @"task_id": @(taskId),
        @"clean_mode": @(cleanMode),
        @"raw_byte_13": @(taskCleanRaw)
    };
    
    // 字节14：OTA进度 + OTA升级状态
    // 位结构：最高位=升级状态(1bit)，低7位=进度(0-100)
    uint8_t otaRaw = bytes[14];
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
    
    // 字节15：配网配置丢失标志（Pair Net Config Lost）
    uint8_t pairNetConfigLost = bytes[15];
    baseDict[@"pair_net_config_lost"] = @{
        @"value": @(pairNetConfigLost),
        @"description": pairNetConfigLost ? @"Config lost" : @"Config normal"
    };
    
    // 字节16：设备锁定状态（Device Locked）
    uint8_t deviceLocked = bytes[16];
    baseDict[@"device_locked"] = @{
        @"value": @(deviceLocked),
        @"description": deviceLocked ? @"Locked" : @"Unlocked"
    };
    
    // 字节17-18：网格X坐标（Grid X）
    // uint16_t类型，小端序解析
    uint16_t gridX = (uint16_t)((bytes[18] << 8) | bytes[17]);
    baseDict[@"grid_x"] = @{
        @"value": @(gridX),
        @"raw_bytes_17_18": @[@(bytes[17]), @(bytes[18])]
    };
    
    // 字节19-20：网格Y坐标（Grid Y）
    // uint16_t类型，小端序解析
    uint16_t gridY = (uint16_t)((bytes[20] << 8) | bytes[19]);
    baseDict[@"grid_y"] = @{
        @"value": @(gridY),
        @"raw_bytes_19_20": @[@(bytes[19]), @(bytes[20])]
    };
    
    // 字节21：保留字段（Reserved 1 byte）
    uint8_t reservedByte21 = bytes[21];
    baseDict[@"reserved_byte_21"] = @(reservedByte21);
    
    return baseDict;
}


@end
