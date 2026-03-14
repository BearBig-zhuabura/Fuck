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
//    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
//    formatter.dateFormat = @"yyyy-MM-dd HH:mm:ss";
//    NSString *updateTime = self.updateTime ?: [formatter stringFromDate:[NSDate date]];
    
    return @{
        @"deviceName": self.deviceName ?: @"",
        @"deviceImage": self.deviceImage ?: @"",
        @"deviceSN": self.deviceSN ?: @"",
        @"deviceMacAddress": self.deviceMacAddress ?: @"",
        @"deviceId": self.deviceId ?: @"",
        @"mqttUrl":self.mqttUrl ?:@"",
        @"wifiName": self.wifiName ?:@"",
        @"wifiRssi": @(self.wifiRssi),
        @"onlineStatus":@(self.onlineStatus),
        @"deviceType": @(self.deviceType),
        @"notificationFlag":@(self.notificationFlag),
        @"battery": @(self.battery),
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
