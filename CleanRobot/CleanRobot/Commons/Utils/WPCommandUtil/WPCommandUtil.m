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
            @"id": [NSDate current10BitTimeStamp]
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"disconnect" result:^(NSDictionary *res) {
        }];
    }
}

///获取设备基本信息
+ (void)getDeviceBaseInfoWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result
{
    if ([[WPBluetoothUtil sharedUtil] getBluetoothIsConnectSuccess]) {
        NSDictionary *payload = @{
            @"DEV": @{},
            @"id": [NSDate current10BitTimeStamp]
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"DEV" result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else if([[WPMQTTClientUtil sharedClient] getMQTTIsConnectSuccess]){
        NSDictionary *payload = @{
            @"method": @"action",
            @"id": [NSDate current10BitTimeStamp],
            @"params": @{
                @"siid": @(5),
                @"aiid": @(1),
                @"in": @[
                    @{
                        @"DEV": @{}
                    }
                ]
            }
        };
        NSString *topic = [NSString stringWithFormat:@"/ctrl/%@/",deviceId];
        [[WPMQTTClientUtil sharedClient] publishMessagePayload:payload toTopic:topic qos:WPMQTTQoSLevelAtMostOnce methods:@"DEV" result:^(NSDictionary *res) {
            NSDictionary *response = res[@"result"];
            NSArray *outres = response[@"out"]?:@[];
            if (outres.count > 0) {
                NSDictionary *item = outres.firstObject;
                NSDictionary *value = item[@"value"];
                if (result) {
                    result(value);
                }
            }
        }];
    }else{
        WPLog(@"mqtt和蓝牙均为连接");
    }
}

///获取设备清洁偏好获取
+ (void)getDeviceCleanPreWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result
{
    if ([[WPBluetoothUtil sharedUtil] getBluetoothIsConnectSuccess]) {
        NSDictionary *payload = @{
            @"get_clean_pre": @{},
            @"id": @(110)
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"get_clean_pre" result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else if([[WPMQTTClientUtil sharedClient] getMQTTIsConnectSuccess]){
        NSDictionary *payload = @{
            @"method": @"action",
            @"id": @(110),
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
        [[WPMQTTClientUtil sharedClient] publishMessagePayload:payload toTopic:topic qos:WPMQTTQoSLevelAtMostOnce methods:@"get_clean_pre" result:^(NSDictionary *res) {
            NSDictionary *response = res[@"result"];
            NSArray *outres = response[@"out"];
            if (outres.count > 0) {
                if (result) {
                    result(outres.firstObject);
                }
            }
        }];
    }else{
        WPLog(@"mqtt和蓝牙均为连接");
    }
}

///蓝牙获取地图信息
+ (void)getMapDataWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result
{
    if ([[WPBluetoothUtil sharedUtil] getBluetoothIsConnectSuccess]) {
        NSDictionary *payload = @{
            @"get_map": @{},
            @"id": [NSDate current10BitTimeStamp]
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"get_map" result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else if([[WPMQTTClientUtil sharedClient] getMQTTIsConnectSuccess]){
        NSDictionary *payload = @{
            @"method": @"action",
            @"id": @(110),
            @"params": @{
                @"siid": @(4),
                @"aiid": @(2),
                @"in": @[
                    @{
                        @"get_map": @{}
                    }
                ]
            }
        };
        NSString *topic = [NSString stringWithFormat:@"/ctrl/%@/",deviceId];
        [[WPMQTTClientUtil sharedClient] publishMessagePayload:payload toTopic:topic qos:WPMQTTQoSLevelAtMostOnce methods:@"get_map" result:^(NSDictionary *res) {
            NSDictionary *response = res[@"result"];
            NSArray *outres = response[@"out"];
            if (outres.count > 0) {
                NSDictionary *item = outres.firstObject;
                NSDictionary *data = item[@"data"];
                if (result) {
                    result(data);
                }
            }
        }];
    }else{
        WPLog(@"mqtt和蓝牙均为连接");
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
            @"id": @(111)
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"switch_mode" result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else if([[WPMQTTClientUtil sharedClient] getMQTTIsConnectSuccess]){
        NSDictionary *payload = @{
            @"method": @"action",
            @"id": @(111),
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
        [[WPMQTTClientUtil sharedClient] publishMessagePayload:payload toTopic:topic qos:WPMQTTQoSLevelAtMostOnce methods:@"switch_mode" result:^(NSDictionary *res) {
            NSDictionary *response = res[@"result"];
            NSArray *outres = response[@"out"];
            if (outres.count > 0) {
                if (result) {
                    result(outres.firstObject);
                }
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
            @"id": [NSDate current10BitTimeStamp],
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"ota_upgrade" result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else if([[WPMQTTClientUtil sharedClient] getMQTTIsConnectSuccess]){
        NSDictionary *payload = @{
            @"method": @"action",
            @"id": [NSDate current10BitTimeStamp],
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
        [[WPMQTTClientUtil sharedClient] publishMessagePayload:payload toTopic:topic qos:WPMQTTQoSLevelAtMostOnce methods:@"ota_upgrade" result:^(NSDictionary *res) {
            NSDictionary *response = res[@"result"];
            NSArray *outres = response[@"out"];
            if (outres.count > 0) {
                if (result) {
                    result(outres.firstObject);
                }
            }
        }];
    }else{
        WPLog(@"mqtt和蓝牙均为连接");
    }
}

///获取所有耗材耐久及更换时间
+ (void)getWasteWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result
{
    if ([[WPBluetoothUtil sharedUtil] getBluetoothIsConnectSuccess]) {
        NSDictionary *payload = @{
            @"get_waste": @{},
            @"id": @(112),
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"get_waste" result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else if([[WPMQTTClientUtil sharedClient] getMQTTIsConnectSuccess]){
        NSDictionary *payload = @{
            @"method": @"action",
            @"id": @(112),
            @"params": @{
                @"siid": @(5),
                @"piid": @(2),
                @"in": @[
                    @{
                        @"get_waste": @{}
                    }
                ]
            }
        };
        NSString *topic = [NSString stringWithFormat:@"/ctrl/%@/",deviceId];
        [[WPMQTTClientUtil sharedClient] publishMessagePayload:payload toTopic:topic qos:WPMQTTQoSLevelAtMostOnce methods:@"get_waste" result:^(NSDictionary *res) {
            NSDictionary *response = res[@"result"];
            NSArray *outres = response[@"out"];
            if (outres.count > 0) {
                if (result) {
                    result(outres.firstObject);
                }
            }
        }];
    }else{
        WPLog(@"mqtt和蓝牙均为连接");
    }
}


///重置滚刷耐久和当前更换时间
+ (void)resetBrushWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result
{
    if ([[WPBluetoothUtil sharedUtil] getBluetoothIsConnectSuccess]) {
        NSDictionary *payload = @{
            @"reset_brush": @{
                @"time": [NSDate current10BitTimeStamp]
            },
            @"id": [NSDate current10BitTimeStamp],
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"reset_brush" result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else if([[WPMQTTClientUtil sharedClient] getMQTTIsConnectSuccess]){
        NSDictionary *payload = @{
            @"method": @"action",
            @"id": [NSDate current10BitTimeStamp],
            @"params": @{
                @"siid": @(5),
                @"piid": @(3),
                @"in": @[
                    @{
                        @"reset_brush": @{
                            @"time": [NSDate current10BitTimeStamp]
                        }
                    }
                ]
            }
        };
        NSString *topic = [NSString stringWithFormat:@"/ctrl/%@/",deviceId];
        [[WPMQTTClientUtil sharedClient] publishMessagePayload:payload toTopic:topic qos:WPMQTTQoSLevelAtMostOnce methods:@"reset_brush" result:^(NSDictionary *res) {
            NSDictionary *response = res[@"result"];
            NSArray *outres = response[@"out"];
            if (outres.count > 0) {
                if (result) {
                    result(outres.firstObject);
                }
            }
        }];
    }else{
        WPLog(@"mqtt和蓝牙均为连接");
    }
}

///重置超细滤网耐久和当前更换时间
+ (void)resetFilterWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result
{
    if ([[WPBluetoothUtil sharedUtil] getBluetoothIsConnectSuccess]) {
        NSDictionary *payload = @{
            @"reset_filter": @{
                @"time": [NSDate current10BitTimeStamp]
            },
            @"id": [NSDate current10BitTimeStamp],
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"reset_filter" result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else if([[WPMQTTClientUtil sharedClient] getMQTTIsConnectSuccess]){
        NSDictionary *payload = @{
            @"method": @"action",
            @"id": [NSDate current10BitTimeStamp],
            @"params": @{
                @"siid": @(5),
                @"piid": @(4),
                @"in": @[
                    @{
                        @"reset_filter": @{
                            @"time": [NSDate current10BitTimeStamp]
                        }
                    }
                ]
            }
        };
        NSString *topic = [NSString stringWithFormat:@"/ctrl/%@/",deviceId];
        [[WPMQTTClientUtil sharedClient] publishMessagePayload:payload toTopic:topic qos:WPMQTTQoSLevelAtMostOnce methods:@"reset_filter" result:^(NSDictionary *res) {
            NSDictionary *response = res[@"result"];
            NSArray *outres = response[@"out"];
            if (outres.count > 0) {
                if (result) {
                    result(outres.firstObject);
                }
            }
        }];
    }else{
        WPLog(@"mqtt和蓝牙均为连接");
    }
}

///重置履带耐久和当前更换时间
+ (void)resetTreadWithDeviceId:(NSString*)deviceId result:(WPSendCommandCallBack)result
{
    if ([[WPBluetoothUtil sharedUtil] getBluetoothIsConnectSuccess]) {
        NSDictionary *payload = @{
            @"reset_tread": @{
                @"time": [NSDate current10BitTimeStamp]
            },
            @"id": [NSDate current10BitTimeStamp],
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"reset_tread" result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else if([[WPMQTTClientUtil sharedClient] getMQTTIsConnectSuccess]){
        NSDictionary *payload = @{
            @"method": @"action",
            @"id": [NSDate current10BitTimeStamp],
            @"params": @{
                @"siid": @(5),
                @"piid": @(5),
                @"in": @[
                    @{
                        @"reset_tread": @{
                            @"time": [NSDate current10BitTimeStamp]
                        }
                    }
                ]
            }
        };
        NSString *topic = [NSString stringWithFormat:@"/ctrl/%@/",deviceId];
        [[WPMQTTClientUtil sharedClient] publishMessagePayload:payload toTopic:topic qos:WPMQTTQoSLevelAtMostOnce methods:@"reset_tread" result:^(NSDictionary *res) {
            NSDictionary *response = res[@"result"];
            NSArray *outres = response[@"out"];
            if (outres.count > 0) {
                if (result) {
                    result(outres.firstObject);
                }
            }
        }];
    }else{
        WPLog(@"mqtt和蓝牙均为连接");
    }
}


///查询清洁日志
+ (void)getCleanLogWithDeviceId:(NSString*)deviceId page:(NSInteger)page result:(WPSendCommandCallBack)result
{
    if ([[WPBluetoothUtil sharedUtil] getBluetoothIsConnectSuccess]) {
        NSDictionary *payload = @{
            @"get_clean_log": @{
                @"index": @(page),
                @"num": @(10)
            },
            @"id": [NSDate current10BitTimeStamp],
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"get_clean_log" result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else if([[WPMQTTClientUtil sharedClient] getMQTTIsConnectSuccess]){
        NSDictionary *payload = @{
            @"method": @"action",
            @"id": [NSDate current10BitTimeStamp],
            @"params": @{
                @"siid": @(5),
                @"aiid": @(1),
                @"in": @[
                    @{
                        @"get_clean_log": @{
                            @"index": @(page),
                            @"num": @(10)
                        }
                    }
                ]
            }
        };
        NSString *topic = [NSString stringWithFormat:@"/ctrl/%@/",deviceId];
        [[WPMQTTClientUtil sharedClient] publishMessagePayload:payload toTopic:topic qos:WPMQTTQoSLevelAtMostOnce methods:@"get_clean_log" result:^(NSDictionary *res) {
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

///查询清洁日志详情
+ (void)getCleanLogDetailWithDeviceId:(NSString*)deviceId taskId:(NSString*)taskId result:(WPSendCommandCallBack)result
{
    if ([[WPBluetoothUtil sharedUtil] getBluetoothIsConnectSuccess]) {
        NSDictionary *payload = @{
            @"get_clean_log_detail": @{
                @"id": [NSString stringWithFormat:@"%@_%@",[NSDate current10BitTimeStamp],taskId]
            },
            @"id": [NSDate current10BitTimeStamp],
        };
        [[WPBluetoothUtil sharedUtil] sendToDeviceData:payload methods:@"get_clean_log_detail" result:^(NSDictionary *res) {
            if (result) {
                result(res);
            }
        }];
    }else if([[WPMQTTClientUtil sharedClient] getMQTTIsConnectSuccess]){
        NSDictionary *payload = @{
            @"method": @"action",
            @"id": [NSDate current10BitTimeStamp],
            @"params": @{
                @"siid": @(5),
                @"aiid": @(1),
                @"in": @[
                    @{
                        @"get_clean_log_detail": @{
                            @"id": [NSString stringWithFormat:@"%@_%@",[NSDate current10BitTimeStamp],taskId]
                        }
                    }
                ]
            }
        };
        NSString *topic = [NSString stringWithFormat:@"/ctrl/%@/",deviceId];
        [[WPMQTTClientUtil sharedClient] publishMessagePayload:payload toTopic:topic qos:WPMQTTQoSLevelAtMostOnce methods:@"get_clean_log_detail" result:^(NSDictionary *res) {
            NSDictionary *response = res[@"result"];
            NSDictionary *outres = response[@"out"];
            if (result) {
                result(outres);
            }
        }];
    }else{
        WPLog(@"mqtt和蓝牙均为连接");
    }
}


@end
