//
//  WPCommandUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/3/16.
//

#import "WPCommandUtil.h"
#import "WPBluetoothUtil.h"
#import "WPMQTTClientUtil.h"
#import "WPParseDataUtil.h"

@implementation WPCommandUtil

///断开连接蓝牙
+ (void)disconnectBluetooth
{
    if ([[WPBluetoothUtil sharedUtil] getBluetoothIsConnectSuccess]) {
        NSDictionary *payload = @{
            @"disconnect": @{},
            @"id": [NSDate current13BitTimeStamp]
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"disconnect" result:^(NSDictionary *res) {
        }];
    }
}

///蓝牙获取设备清洁偏好获取
+ (void)getDeviceCleanPreWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result
{
    if ([[WPBluetoothUtil sharedUtil] getBluetoothIsConnectSuccess]) {
        NSDictionary *payload = @{
            @"get_clean_pre": @{},
            @"id": [NSDate current13BitTimeStamp]
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"get_clean_pre" result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else if([[WPMQTTClientUtil sharedClient] getMQTTIsConnectSuccess]){
        NSDictionary *payload = @{
            @"method": @"action",
            @"id": [NSDate current13BitTimeStamp],
            @"params": @{
                @"siid": @(2),
                @"aiid": @(4),
                @"in": @[
                    @{
                        @"get_clean_pre": @{}
                    }
                ]
            }
        };
        NSString *topic = [NSString stringWithFormat:@"/ctrl/%@/",deviceId];
        [[WPMQTTClientUtil sharedClient] publishMessagePayload:payload toTopic:topic qos:WPMQTTQoSLevelAtMostOnce result:^(NSDictionary *res) {
            NSDictionary *response = res[@"result"];
            NSArray *outres = response[@"out"];
            if (result) {
                result(outres.firstObject);
            }
        }];
    }else{
        WPLog(@"mqtt和蓝牙均为连接");
    }
}

///蓝牙获取地图信息
+ (void)getMapDataWithResult:(WPSendCommandCallBack)result
{
    if ([[WPBluetoothUtil sharedUtil] getBluetoothIsConnectSuccess]) {
        NSDictionary *payload = @{
            @"get_map": @{},
            @"id": [NSDate current13BitTimeStamp]
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"get_map" result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }
}

///切换清洁模式
+ (void)switchModeWithDeviceId:(NSString *)deviceId mode:(NSInteger)mode cleanMode:(NSInteger)cleanMode result:(nonnull WPSendCommandCallBack)result
{
    if ([[WPBluetoothUtil sharedUtil] getBluetoothIsConnectSuccess]) {
        NSDictionary *payload = @{
            @"switch_mode":@{
                @"mode":@(mode),
                @"clean_pre": @(cleanMode)
            },
            @"id": [NSDate current13BitTimeStamp]
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"switch_mode" result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else if([[WPMQTTClientUtil sharedClient] getMQTTIsConnectSuccess]){
        NSDictionary *payload = @{
            @"method": @"action",
            @"id": [NSDate current13BitTimeStamp],
            @"params": @{
                @"siid": @(2),
                @"aiid": @(3),
                @"in": @[
                    @{
                        @"switch_mode": @{
                            @"mode": @(mode),
                            @"clean_pre": @(cleanMode)
                        }
                    }
                ]
            }
        };
        NSString *topic = [NSString stringWithFormat:@"/ctrl/%@/",deviceId];
        [[WPMQTTClientUtil sharedClient] publishMessagePayload:payload toTopic:topic qos:WPMQTTQoSLevelAtMostOnce result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else{
        WPLog(@"mqtt和蓝牙均为连接");
    }
}

///OTA升级
+ (void)otaUpdateWithDeviceId:(NSString *)deviceId version:(NSString *)version downLoadUrl:(NSString *)downLoadUrl md5Hash:(NSString *)md5Hash result:(nonnull WPSendCommandCallBack)result
{
    if ([[WPBluetoothUtil sharedUtil] getBluetoothIsConnectSuccess]) {
        NSDictionary *payload = @{
            @"ota_upgrade": @{
                @"version": version,
                @"download_url": downLoadUrl,
                @"md5_hash": md5Hash,
                @"force_upgrade": @(false),
                @"user_confirm": @(true)
            },
            @"id": [NSDate current13BitTimeStamp],
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"ota_upgrade" result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else if([[WPMQTTClientUtil sharedClient] getMQTTIsConnectSuccess]){
        NSDictionary *payload = @{
            @"method": @"action",
            @"id": [NSDate current13BitTimeStamp],
            @"params": @{
                @"siid": @(1),
                @"aiid": @(1),
                @"in": @[
                    @{
                        @"ota_upgrade": @{
                            @"version": version,
                            @"download_url": downLoadUrl,
                            @"md5_hash": md5Hash,
                            @"force_upgrade": @(false)
                        }
                    }
                ]
            }
        };
        NSString *topic = [NSString stringWithFormat:@"/ctrl/%@/",deviceId];
        [[WPMQTTClientUtil sharedClient] publishMessagePayload:payload toTopic:topic qos:WPMQTTQoSLevelAtMostOnce result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else{
        WPLog(@"mqtt和蓝牙均为连接");
    }
}



@end
