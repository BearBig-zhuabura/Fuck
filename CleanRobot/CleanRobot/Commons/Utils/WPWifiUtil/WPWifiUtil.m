//
//  WPWifiUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import "WPWifiUtil.h"
#import <NetworkExtension/NetworkExtension.h>
#import <SystemConfiguration/CaptiveNetwork.h>
@interface WPWifiUtil ()

@end

@implementation WPWifiUtil


static WPWifiUtil *_sharedInstance = nil;
static CLLocationManager *_locationManager = nil;
static void (^_completionBlock)(NSString * _Nullable, NSString * _Nullable, NSError * _Nullable) = nil;

#pragma mark - 单例初始化
+ (instancetype)sharedUtil {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _sharedInstance = [[self alloc] init];
        // 初始化位置管理器
        _locationManager = [[CLLocationManager alloc] init];
        _locationManager.delegate = _sharedInstance;
    });
    return _sharedInstance;
}

// 重写allocWithZone防止重复创建实例
+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _sharedInstance = [super allocWithZone:zone];
    });
    return _sharedInstance;
}

#pragma mark - 核心方法实现
- (void)getCurrentWiFiInfoWithCompletion:(void (^)(NSString * _Nullable ssid, NSString * _Nullable bssid, NSError * _Nullable error))completion {
    _completionBlock = completion;
    
    if (@available(iOS 15.0, *)) {
        // 获取位置权限状态（iOS15+直接用新API）
        CLAuthorizationStatus status = _locationManager.authorizationStatus;
        
        if (status == kCLAuthorizationStatusNotDetermined) {
            [_locationManager requestWhenInUseAuthorization];
            return;
        }
        
        if (status != kCLAuthorizationStatusAuthorizedWhenInUse && status != kCLAuthorizationStatusAuthorizedAlways) {
            NSError *error = [NSError errorWithDomain:@"WiFiError" code:-1 userInfo:@{NSLocalizedDescriptionKey: @"请在「设置-隐私-位置服务」中开启本App的位置权限"}];
            completion(nil, nil, error);
            return;
        }
        
        // 4. 修复函数调用+类型转换：先判断函数是否存在，再安全调用
        NSDictionary *wifiDict = nil;
        if (&CNCopyCurrentNetworkInfo != NULL) {
            // 正确的类型转换：CFDictionaryRef → NSDictionary*
            CFDictionaryRef cfWifiDict = CNCopyCurrentNetworkInfo((__bridge CFStringRef)@"en0");
            if (cfWifiDict != NULL) {
                wifiDict = (__bridge_transfer NSDictionary *)cfWifiDict;
            }
        }
        
        NSString *ssid = wifiDict[@"SSID"];
        NSString *bssid = wifiDict[@"BSSID"];
        
        WPLog(@"✅ wifi名称---%@", ssid);
        WPLog(@"✅ wifi mac地址---%@", bssid);
        
        if (ssid && bssid) {
            completion(ssid, bssid, nil);
        } else {
            NSError *error = [NSError errorWithDomain:@"WiFiError" code:-2 userInfo:@{NSLocalizedDescriptionKey: @"未连接WiFi，或无法获取WiFi信息（请确认设备已连WiFi且位置权限已开）"}];
            completion(nil, nil, error);
        }
    } else {
        NSError *error = [NSError errorWithDomain:@"WiFiError" code:-3 userInfo:@{NSLocalizedDescriptionKey: @"仅支持iOS 15及以上系统"}];
        completion(nil, nil, error);
    }
}
#pragma mark - CLLocationManagerDelegate
- (void)locationManagerDidChangeAuthorization:(CLLocationManager *)manager API_AVAILABLE(ios(14.0))
{
    if (_completionBlock) {
        [self getCurrentWiFiInfoWithCompletion:_completionBlock];
    }
}
@end
