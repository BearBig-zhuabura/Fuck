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
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.dateFormat = @"yyyy-MM-dd HH:mm:ss";
    NSString *updateTime = self.updateTime ?: [formatter stringFromDate:[NSDate date]];
    
    return @{
        @"name": self.name ?: @"",
        @"sn": self.sn ?: @"",
        @"macAddress": self.macAddress ?: @"",
        @"did": self.did ?: @"",
        @"battery": @(self.battery),
        @"status": @(self.status),
        @"mode": @(self.mode),
        @"updateTime": updateTime
    };
}

+ (instancetype)deviceWithDictionary:(NSDictionary *)dict
{
    CRDeviceModel *device = [[self alloc] init];
    device.name = dict[@"name"];
    device.sn = dict[@"sn"];
    device.macAddress = dict[@"macAddress"];
    device.did = dict[@"did"];
    device.battery = [dict[@"battery"] integerValue];
    device.status = [dict[@"status"] integerValue];
    device.mode = [dict[@"mode"] integerValue];
    device.updateTime = dict[@"updateTime"];
    return device;
}
@end
