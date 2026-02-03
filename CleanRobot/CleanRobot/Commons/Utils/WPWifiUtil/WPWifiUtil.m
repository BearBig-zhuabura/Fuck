//
//  WPWifiUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import "WPWifiUtil.h"
#import <SystemConfiguration/CaptiveNetwork.h>
#import <CoreLocation/CoreLocation.h>

@interface WPWifiUtil ()<CLLocationManagerDelegate>
@property (nonatomic, strong)CLLocationManager *locationManager;
@property (nonatomic, copy)void(^completion)(NSString * _Nullable wifiName, NSError * _Nullable error);

@end

@implementation WPWifiUtil

#pragma mark - 单例

+ (instancetype)sharedUtil {
    static WPWifiUtil *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    return sharedInstance;
}

#pragma mark - 公开方法
- (void)getCurrentWiFiNameWithCompletion:(void(^)(NSString * _Nullable wifiName, NSError * _Nullable error))completion
{
    if (!completion) return;
    
    //模拟器直接返回错误
    #if TARGET_IPHONE_SIMULATOR
    NSError *error = [NSError errorWithDomain:@"WPWifiUtil" code:-1 userInfo:@{NSLocalizedDescriptionKey: @"模拟器不支持获取WiFi信息"}];
    completion(nil, error);
    return;
    #endif
    
    WPWifiUtil *wifiUtil = [[WPWifiUtil alloc] init];
    wifiUtil.completion = completion;
    
    // 申请定位权限（获取WiFi名称）
    wifiUtil.locationManager = [[CLLocationManager alloc] init];
    wifiUtil.locationManager.delegate = wifiUtil;
    [wifiUtil.locationManager requestWhenInUseAuthorization];
}

#pragma mark - CLLocationManagerDelegate
- (void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status
{
    switch (status) {
        case kCLAuthorizationStatusAuthorizedWhenInUse:
        case kCLAuthorizationStatusAuthorizedAlways: {
            // 权限已授权，获取WiFi信息
            [self fetchWiFiName];
            break;
        }
        case kCLAuthorizationStatusDenied:
        case kCLAuthorizationStatusRestricted: {
            // 权限被拒绝
            NSError *error = [NSError errorWithDomain:@"WPWifiUtil" code:-3 userInfo:@{NSLocalizedDescriptionKey: @"定位权限被拒绝，无法获取WiFi信息，请在设置中开启"}];
            self.completion(nil, error);
            break;
        }
        case kCLAuthorizationStatusNotDetermined:
            // 权限未决定（等待用户选择）
            break;
        default:
            break;
    }
}

#pragma mark - 获取WiFi名称
- (void)fetchWiFiName
{
    // 获取当前WiFi信息
    NSDictionary *wifiInfo = (__bridge NSDictionary *)CNCopyCurrentNetworkInfo((__bridge CFStringRef)@"en0");
    if (wifiInfo && wifiInfo[@"SSID"]) {
        // 获取到WiFi名称
        self.completion(wifiInfo[@"SSID"], nil);
    } else {
        // 未连接WiFi或获取失败
        NSError *error = [NSError errorWithDomain:@"WPWifiUtil" code:-5 userInfo:@{NSLocalizedDescriptionKey: @"未连接WiFi或无法获取WiFi信息"}];
        self.completion(nil, error);
    }
}

@end
