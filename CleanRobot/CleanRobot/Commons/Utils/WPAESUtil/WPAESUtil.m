//
//  WPAESUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/21.
//

#import "WPAESUtil.h"

#import <CommonCrypto/CommonDigest.h>
#import <CommonCrypto/CommonCryptor.h>

//加密与解密的秘钥 偏移量  使用时需要替换
static NSString *key = @"keyString";
static NSString *iv = @"iv";

@implementation WPAESUtil

///常规固定key iv
+ (NSString *)encryptPlainString:(NSString *)plainStr
{
    //计算key 和iv bytes
    char keyPtr[kCCKeySizeAES128 + 1];
    memset(keyPtr, 0, sizeof(keyPtr));
    [key getCString:keyPtr maxLength:sizeof(keyPtr) encoding:NSUTF8StringEncoding];
    char ivPtr[kCCKeySizeAES128 + 1];
    memset(ivPtr, 0, sizeof(ivPtr));
    [iv getCString:ivPtr maxLength:sizeof(ivPtr) encoding:NSUTF8StringEncoding];
    
    
    NSData *plainData = [plainStr dataUsingEncoding:NSUTF8StringEncoding];
    NSUInteger plainLength = [plainData length];
    NSUInteger diff = kCCKeySizeAES128 - (plainLength%kCCKeySizeAES128);
    NSUInteger newSize = 0;
    if (diff>0) {
        newSize = plainLength + diff;
    }
    char plainPtr[newSize];
    memcpy(plainPtr, [plainData bytes], plainLength);
    for (int i = 0; i<diff; i++) {
        plainPtr[i+plainLength] = 0x00;
    }
    size_t bufferSize = newSize + kCCKeySizeAES128;
    void *buffer = malloc(bufferSize);
    memset(buffer, 0, bufferSize);
    size_t numBytesEncrypted = 0;
    CCCryptorStatus cryptStatus = CCCrypt(kCCEncrypt, kCCAlgorithmAES128, 0x0000, keyPtr, kCCKeySizeAES128, ivPtr, plainPtr, sizeof(plainPtr), buffer, bufferSize, &numBytesEncrypted);

    if (cryptStatus == kCCSuccess) {
        NSData *encryptData = [NSData dataWithBytesNoCopy:buffer length:numBytesEncrypted];
        //对加密后的二进制数据进行base64转码
        return [encryptData base64EncodedStringWithOptions:NSDataBase64Encoding64CharacterLineLength];
    }else{
        free(buffer);
        return nil;
    }
}
 
+ (NSString *)decryptSecretString:(NSString *)secretStr
{
    //计算key 和iv bytes
    char keyPtr[kCCKeySizeAES128 + 1];
    memset(keyPtr, 0, sizeof(keyPtr));
    [key getCString:keyPtr maxLength:sizeof(keyPtr) encoding:NSUTF8StringEncoding];
    char ivPtr[kCCKeySizeAES128 + 1];
    memset(ivPtr, 0, sizeof(ivPtr));
    [iv getCString:ivPtr maxLength:sizeof(ivPtr) encoding:NSUTF8StringEncoding];
    //先对加密的字符串进行base64解码
    NSData *decodeData = [[NSData alloc] initWithBase64EncodedString:secretStr options:NSDataBase64DecodingIgnoreUnknownCharacters];
    
    NSUInteger decodeDataLength = [decodeData length];
    size_t bufferSize = decodeDataLength + kCCBlockSizeAES128;
    void *buffer = malloc(bufferSize);
    size_t numBytesEncrypted = 0;
    CCCryptorStatus cryptStatus = CCCrypt(kCCEncrypt, kCCAlgorithmAES128, 0x0000, keyPtr, kCCBlockSizeAES128, ivPtr, [decodeData bytes], decodeDataLength, buffer, bufferSize, &numBytesEncrypted);
     
    if (cryptStatus == kCCSuccess) {
        NSData *data = [NSData dataWithBytesNoCopy:buffer length:numBytesEncrypted];
        NSString *result = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        return result;
    }
    else
    {
        free(buffer);
        return nil;
    }
}


//加密
+ (NSString *)encryptCommonWithPlainString:(NSString *)plainStr withKey:(NSString *)key
{
    NSString *newPlainText = [plainStr stringByReplacingOccurrencesOfString:@" " withString:@""];
    newPlainText = [newPlainText stringByReplacingOccurrencesOfString:@"\n" withString:@""];
    
    NSString *keys = @"";
    NSData *plainTextData = [newPlainText dataUsingEncoding:NSUTF8StringEncoding];
    NSUInteger dataLength = plainTextData.length;
    // 为结束符'\\0' +1
    char keyPtr[kCCKeySizeAES256 + 1];
    memset(keyPtr, 0, sizeof(keyPtr));
    [keys getCString:keyPtr maxLength:sizeof(keyPtr) encoding:NSUTF8StringEncoding];
    // 密文长度 <= 明文长度 + BlockSize
    size_t encryptSize = dataLength + kCCBlockSizeAES128;
    void *encryptedBytes = malloc(encryptSize);
    size_t actualOutSize = 0;
    NSString *const kInitVector = [keys substringToIndex:16]; //16位偏移，CBC模式才有
    NSData *initVector = [kInitVector dataUsingEncoding:NSUTF8StringEncoding];
    CCCryptorStatus cryptStatus = CCCrypt(
        kCCEncrypt,//kCCEncrypt 代表加密 kCCDecrypt代表解密
        kCCAlgorithmAES128,//加密算法
        kCCOptionPKCS7Padding,  // 系统默认使用 CBC，然后指明使用 PKCS7Padding，iOS只有CBC和ECB模式，如果想使用ECB模式，可以这样编写  kCCOptionPKCS7Padding | kCCOptionECBMode
        keyPtr,//公钥
        kCCKeySizeAES256,//密钥长度
        initVector.bytes,//偏移字符串
        plainTextData.bytes,//编码内容
        dataLength,//数据长度
        encryptedBytes,//加密输出缓冲区
        encryptSize,//加密输出缓冲区大小
        &actualOutSize
    );//实际输出大小
    if (cryptStatus == kCCSuccess) {
        // 返回编码后的数据
        NSData * encryptData = [NSData dataWithBytesNoCopy:encryptedBytes length:actualOutSize];
        NSString *encryptStr = [encryptData base64EncodedStringWithOptions:NSDataBase64Encoding64CharacterLineLength];
        encryptStr = [encryptStr stringByReplacingOccurrencesOfString:@"\\" withString:@""];
        encryptStr = [encryptStr stringByReplacingOccurrencesOfString:@"\r\n" withString:@""];
        return encryptStr;
    }
    free(encryptedBytes);
    return nil;
}

// 解密
+ (NSString *)decryptCommonWithSecretString:(NSString *)secretStr withKey:(NSString *)key
{
    if (secretStr == nil) {
        return @"";
    }
    NSString *keys = @"";
    // 设置秘钥
    NSData *keyData = [keys dataUsingEncoding:NSUTF8StringEncoding];
    uint8_t cKey[kCCKeySizeAES256];
    bzero(cKey, sizeof(cKey));
    [keyData getBytes:cKey length:kCCKeySizeAES256];
    
    // 设置iv
    uint8_t cIv[kCCBlockSizeAES128];
    bzero(cIv, kCCBlockSizeAES128);
    NSString *const kInitVector = [keys substringToIndex:16]; //16位偏移，CBC模式才有
    NSData *initVector =[kInitVector dataUsingEncoding:NSUTF8StringEncoding];
    [initVector getBytes:cIv length:kCCBlockSizeAES128]; //需要将偏移量
    //先对加密的字符串进行base64解码
    NSData *decodeData = [[NSData alloc] initWithBase64EncodedString:secretStr options:0];
    size_t bufferSize = [decodeData length] + kCCBlockSizeAES128;
    void *buffer = malloc(bufferSize);
    size_t numBytesDecrypted = 0;
    CCCryptorStatus cryptStatus = CCCrypt(kCCDecrypt,
                                          kCCAlgorithmAES128,
                                          kCCOptionPKCS7Padding,
                                          cKey,
                                          kCCKeySizeAES256,
                                          cIv,
                                          decodeData.bytes,
                                          decodeData.length,
                                          buffer,
                                          bufferSize,
                                          &numBytesDecrypted);
    
    if (cryptStatus == kCCSuccess) {
        NSData *data = [NSData dataWithBytesNoCopy:buffer length:numBytesDecrypted];
        NSString *res = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        return res;
    } else {
        free(buffer);
        return nil;
    }
}

//对data数据加密
+ (NSString *)encryptPlainData:(NSData *)plainData withKey:(NSString *)key
{
    NSData *keyData = [self parseAESKey:key];
    if (!keyData || keyData.length != 16) {
        NSLog(@"Error: Invalid AES key length");
        return nil;
    }
    
    size_t bufferSize = plainData.length + kCCBlockSizeAES128;
    void *buffer = malloc(bufferSize);
    if (!buffer) return nil;
    
    size_t encryptedSize = 0;
    CCCryptorStatus status = CCCrypt(kCCEncrypt,
                                     kCCAlgorithmAES,
                                     kCCOptionECBMode | kCCOptionPKCS7Padding,
                                     keyData.bytes,
                                     kCCKeySizeAES128,
                                     NULL,
                                     plainData.bytes,
                                     plainData.length,
                                     buffer,
                                     bufferSize,
                                     &encryptedSize);
    
    if (status == kCCSuccess) {
       NSData* encryptedData = [NSData dataWithBytesNoCopy:buffer length:encryptedSize freeWhenDone:YES];
        NSString *encryptedString = [encryptedData base64EncodedStringWithOptions:0];
       return encryptedString;
    } else {
        free(buffer);
        WPLog(@"Error during encryption: %d", status);
        return nil;
    }
    
}

+ (NSString *)decryptSecretData:(NSData *)secretData withKey:(NSString *)key
{
    NSData *keyData = [self parseAESKey:key];
    if (!keyData || keyData.length != 16) {
        WPLog(@"Error: Invalid AES key length");
        return nil;
    }
    
    size_t bufferSize = secretData.length + kCCBlockSizeAES128;
    void *buffer = malloc(bufferSize);
    if (!buffer) return nil;
    
    size_t decryptedSize = 0;
    CCCryptorStatus status = CCCrypt(kCCDecrypt,
                                     kCCAlgorithmAES,
                                     kCCOptionECBMode | kCCOptionPKCS7Padding,
                                     keyData.bytes,
                                     kCCKeySizeAES128,
                                     NULL,
                                     secretData.bytes,
                                     secretData.length,
                                     buffer,
                                     bufferSize,
                                     &decryptedSize);
    
    if (status == kCCSuccess) {
        NSData *decryptedData = [NSData dataWithBytesNoCopy:buffer length:decryptedSize freeWhenDone:YES];
        NSString *decryptedString = [[NSString alloc] initWithData:decryptedData encoding:NSUTF8StringEncoding];
        return decryptedString;
    } else {
        free(buffer);
        WPLog(@"Error during decryption: %d", status);
        return nil;
    }
}

+ (NSData *)parseAESKey:(NSString *)hex
{
    if (hex.length != 16) {
        WPLog(@"Invalid AES key length: %@", hex);
        return nil;
    }
    
    NSMutableData *keyData = [NSMutableData dataWithCapacity:16];
    const char *chars = [hex UTF8String];
    for (int i = 0; i < 16; i++) {
        unsigned char c = chars[i];
        uint8_t value = (c >= 'a') ? (c - 'a' + 10) : (c - '0');
        [keyData appendBytes:&value length:1];
    }
    return [keyData copy];
}

#pragma mark - 新增方法

+ (NSData * _Nullable)encryptData:(NSData *)plainData
                          withKey:(NSData *)key
                             withIV:(NSData *)iv {
    
    if (!plainData || !key || !iv) {
        WPLog(@"加密参数为空");
        return nil;
    }
    
    if (key.length != kCCKeySizeAES128 && 
        key.length != kCCKeySizeAES192 && 
        key.length != kCCKeySizeAES256) {
        WPLog(@"密钥长度错误: %lu，必须为16/24/32字节", (unsigned long)key.length);
        return nil;
    }
    
    if (iv.length != kCCBlockSizeAES128) {
        WPLog(@"IV长度错误: %lu，必须为16字节", (unsigned long)iv.length);
        return nil;
    }
    
    CCCryptorStatus cryptStatus;
    CCCryptorRef cryptor = NULL;
    
    cryptStatus = CCCryptorCreate(kCCEncrypt,
                                kCCAlgorithmAES,
                                kCCOptionPKCS7Padding,
                                key.bytes,
                                key.length,
                                iv.bytes,
                                &cryptor);
    
    if (cryptStatus != kCCSuccess) {
        WPLog(@"创建加密器失败: %d", cryptStatus);
        return nil;
    }
    
    size_t bufferSize = plainData.length + kCCBlockSizeAES128;
    void *buffer = malloc(bufferSize);
    if (!buffer) {
        WPLog(@"内存分配失败");
        CCCryptorRelease(cryptor);
        return nil;
    }
    
    size_t numBytesEncrypted = 0;
    cryptStatus = CCCryptorUpdate(cryptor,
                                  plainData.bytes,
                                  plainData.length,
                                  buffer,
                                  bufferSize,
                                  &numBytesEncrypted);
    
    if (cryptStatus != kCCSuccess) {
        WPLog(@"加密更新失败: %d", cryptStatus);
        free(buffer);
        CCCryptorRelease(cryptor);
        return nil;
    }
    
    size_t finalSize = 0;
    cryptStatus = CCCryptorFinal(cryptor,
                                 buffer + numBytesEncrypted,
                                 bufferSize - numBytesEncrypted,
                                 &finalSize);
    
    if (cryptStatus != kCCSuccess) {
        WPLog(@"加密完成失败: %d", cryptStatus);
        free(buffer);
        CCCryptorRelease(cryptor);
        return nil;
    }
    
    NSData *encryptedData = [NSData dataWithBytes:buffer length:numBytesEncrypted + finalSize];
    
    free(buffer);
    CCCryptorRelease(cryptor);
    
    return encryptedData;
}

+ (NSData * _Nullable)decryptData:(NSData *)cipherData
                          withKey:(NSData *)key
                             withIV:(NSData *)iv {
    
    if (!cipherData || !key || !iv) {
        WPLog(@"解密参数为空");
        return nil;
    }
    
    if (key.length != kCCKeySizeAES128 && 
        key.length != kCCKeySizeAES192 && 
        key.length != kCCKeySizeAES256) {
        WPLog(@"密钥长度错误: %lu，必须为16/24/32字节", (unsigned long)key.length);
        return nil;
    }
    
    if (iv.length != kCCBlockSizeAES128) {
        WPLog(@"IV长度错误: %lu，必须为16字节", (unsigned long)iv.length);
        return nil;
    }
    
    CCCryptorStatus cryptStatus;
    CCCryptorRef cryptor = NULL;
    
    cryptStatus = CCCryptorCreate(kCCDecrypt,
                                kCCAlgorithmAES,
                                kCCOptionPKCS7Padding,
                                key.bytes,
                                key.length,
                                iv.bytes,
                                &cryptor);
    
    if (cryptStatus != kCCSuccess) {
        WPLog(@"创建解密器失败: %d", cryptStatus);
        return nil;
    }
    
    size_t bufferSize = cipherData.length + kCCBlockSizeAES128;
    void *buffer = malloc(bufferSize);
    if (!buffer) {
        WPLog(@"内存分配失败");
        CCCryptorRelease(cryptor);
        return nil;
    }
    
    size_t numBytesDecrypted = 0;
    cryptStatus = CCCryptorUpdate(cryptor,
                                  cipherData.bytes,
                                  cipherData.length,
                                  buffer,
                                  bufferSize,
                                  &numBytesDecrypted);
    
    if (cryptStatus != kCCSuccess) {
        WPLog(@"解密更新失败: %d", cryptStatus);
        free(buffer);
        CCCryptorRelease(cryptor);
        return nil;
    }
    
    size_t finalSize = 0;
    cryptStatus = CCCryptorFinal(cryptor,
                                 buffer + numBytesDecrypted,
                                 bufferSize - numBytesDecrypted,
                                 &finalSize);
    
    if (cryptStatus != kCCSuccess) {
        WPLog(@"解密完成失败: %d", cryptStatus);
        free(buffer);
        CCCryptorRelease(cryptor);
        return nil;
    }
    
    NSData *decryptedData = [NSData dataWithBytes:buffer length:numBytesDecrypted + finalSize];
    
    free(buffer);
    CCCryptorRelease(cryptor);
    
    return decryptedData;
}

+ (NSData *)generateIVWithDeviceId:(NSString *)deviceId ivs:(NSString*)ivs {
    if (!deviceId) {
        WPLog(@"设备ID为空，使用默认IV");
        // 返回全零的IV
        char zeroIV[kCCBlockSizeAES128] = {0};
        return [NSData dataWithBytes:zeroIV length:kCCBlockSizeAES128];
    }
    
    // 构造IV字符串：deviceId + "1111111111111111"
    NSString *ivString = [deviceId stringByAppendingString:ivs];
    
    // 转换为UTF-8字节
    NSData *ivData = [ivString dataUsingEncoding:NSUTF8StringEncoding];
    
    // 确保IV为16字节
    NSMutableData *resultIV = [NSMutableData dataWithLength:kCCBlockSizeAES128];
    
    if (ivData.length >= kCCBlockSizeAES128) {
        // 如果长度足够，取前16字节
        [resultIV replaceBytesInRange:NSMakeRange(0, kCCBlockSizeAES128)
                      withBytes:ivData.bytes
                          length:kCCBlockSizeAES128];
    } else {
        // 如果长度不足，复制可用字节，剩余补0
        [resultIV replaceBytesInRange:NSMakeRange(0, ivData.length)
                      withBytes:ivData.bytes
                          length:ivData.length];
        // 剩余字节已经自动为0
    }
    
    WPLog(@"生成IV，设备ID: %@, IV: %@", deviceId, [self hexStringFromData:resultIV]);
    
    return resultIV;
}

+ (NSString * _Nullable)encryptString:(NSString *)plainString
                             withKey:(NSData *)key
                                withIV:(NSData *)iv {
    
    if (!plainString) {
        WPLog(@"明文字符串为空");
        return nil;
    }
    
    NSData *plainData = [plainString dataUsingEncoding:NSUTF8StringEncoding];
    NSData *encryptedData = [self encryptData:plainData withKey:key withIV:iv];
    
    if (!encryptedData) {
        return nil;
    }
    
    return [encryptedData base64EncodedStringWithOptions:0];
}

+ (NSString * _Nullable)decryptString:(NSString *)cipherString
                             withKey:(NSData *)key
                                withIV:(NSData *)iv {
    
    if (!cipherString) {
        WPLog(@"加密字符串为空");
        return nil;
    }
    
    NSData *cipherData = [[NSData alloc] initWithBase64EncodedString:cipherString options:0];
    if (!cipherData) {
        WPLog(@"Base64解码失败");
        return nil;
    }
    
    NSData *decryptedData = [self decryptData:cipherData withKey:key withIV:iv];
    
    if (!decryptedData) {
        return nil;
    }
    
    return [[NSString alloc] initWithData:decryptedData encoding:NSUTF8StringEncoding];
}

+ (NSString *)hexStringFromData:(NSData *)data {
    if (!data) {
        return @"(null)";
    }
    
    NSMutableString *hexString = [NSMutableString stringWithCapacity:data.length * 2];
    const unsigned char *bytes = data.bytes;
    
    for (NSUInteger i = 0; i < data.length; i++) {
        [hexString appendFormat:@"%02X ", bytes[i]];
    }
    
    return [hexString stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
}

@end
