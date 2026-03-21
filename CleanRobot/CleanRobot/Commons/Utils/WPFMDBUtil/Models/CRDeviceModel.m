//
//  CRDeviceModel.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/10.
//

#import "CRDeviceModel.h"

@implementation CRDeviceModel
- (NSDictionary *)toDictionary
{
    return @{
        @"deviceId": self.deviceId ?: @"",
        @"deviceName": self.deviceName ?: @"",
        @"deviceImage": self.deviceImage ?: @"",
        @"deviceMacAddress": self.deviceMacAddress ?: @"",
        @"deviceSN": self.deviceSN ?: @"",
        @"mqttUrl":self.mqttUrl ?:@"",
        @"wifiName": self.wifiName ?:@"",
        @"wifiRssi": @(self.wifiRssi),
        @"onlineStatus":@(self.onlineStatus),
        @"battery": @(self.battery),
        @"deviceType": @(self.deviceType),
        @"notificationFlag":@(self.notificationFlag),
        @"status": @(self.status),
        @"mode": @(self.mode),
        @"cleanMode":@(self.cleanMode),
        @"outletPoints": self.outletPoints?:@"0,0",
        @"waitTime": self.waitTime?:@"",
        @"runTime": self.runTime?:@"",
        @"runArea": @(self.runArea),
        @"hardwareVersion": self.hardwareVersion ?:@"",
        @"version": self.version ?:@"",
        @"userCode": self.userCode ?:@"",
        @"updateTime": self.updateTime?:@"",
    };
}

@end
