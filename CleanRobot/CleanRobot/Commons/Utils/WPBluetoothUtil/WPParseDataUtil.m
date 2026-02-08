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

///创建断开连接请求
+ (NSString *)createDisconnectRequest
{
    NSError *error = nil;
    
    // 构建payload对象
    NSDictionary *disconnectDict = @{};
    NSDictionary *payloadDict = @{@"disconnect": disconnectDict};
    NSDictionary *requestDict = @{@"payload": payloadDict};
    
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:requestDict
                                                       options:0
                                                         error:&error];
    
    if (error) {
        NSLog(@"创建断开连接请求失败: %@", error.localizedDescription);
        return @"{}";
    }
    
    return [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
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
        [hexString appendFormat:@"%02X ", bytes[i]];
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


@end
