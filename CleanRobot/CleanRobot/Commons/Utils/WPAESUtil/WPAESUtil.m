//
//  WPAESUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/21.
//

#import "WPAESUtil.h"

#import <CommonCrypto/CommonDigest.h>
#import <CommonCrypto/CommonCryptor.h>

//加密与解密的秘钥 偏移量
static NSString *key = @"qhboc.tc.farmer#";
static NSString *iv = @"2022073023000001";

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
//    if ([keyStr isEqualToString:@""]) {
//        //取用户id的前16位，后16位
//        NSString *userId = LhkhGetUserDefaults(Lhkh_UserId);
//        if (LhkhStrIsNotEmpty(userId)) {
//            NSString *keys0 = [userId substringToIndex:16];
//            NSString *keys1 = [userId substringFromIndex:userId.length - 16];
//            keys = StringConnect(keys0, keys1);
//        }else{
//            return plainText;
//        }
//    }else{
//        NSString *keys0 = [keyStr substringToIndex:16];
//        NSString *keys1 = [keyStr substringFromIndex:keyStr.length - 16];
//        keys = StringConnect(keys0, keys1);
//    }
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
//    if ([keyStr isEqualToString:@""]) {
//        //取用户id的前16位，后16位
//        NSString *userId = LhkhGetUserDefaults(Lhkh_UserId);
//        if (LhkhStrIsNotEmpty(userId) && userId.length >= 16) {
//            NSString *keys0 = [userId substringToIndex:16];
//            NSString *keys1 = [userId substringFromIndex:userId.length - 16];
//            keys = StringConnect(keys0, keys1);
//        }else{
//            return plainText;
//        }
//    }else{
//        if (LhkhStrIsNotEmpty(keyStr) && keyStr.length >= 16) {
//            NSString *keys0 = [keyStr substringToIndex:16];
//            NSString *keys1 = [keyStr substringFromIndex:keyStr.length - 16];
//            keys = StringConnect(keys0, keys1);
//        }
//        
//    }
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

@end
