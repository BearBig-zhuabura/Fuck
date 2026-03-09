//
//  CRTaskModel.m
//  CleanRobot
//
//  Created by YJKJ on 2026/3/9.
//

#import "CRTaskModel.h"

@implementation CRTaskModel
- (NSDictionary *)toDictionary
{
    return @{
        @"deviceName": self.deviceName ?: @"",
        @"deviceId": self.deviceId ?: @"",
        @"deviceSN": self.deviceSN ?: @"",
        @"deviceMode": @(self.deviceMode),
        @"deviceModeName": self.deviceModeName ?: @"",
        @"deviceCleanMode": @(self.deviceCleanMode),
        @"deviceCleanModeName": self.deviceCleanModeName ?: @"",
        @"taskName": self.taskName ?: @"",
        @"taskId": self.taskId ?: @"",
        @"taskTime": self.taskTime ?: @"",
        @"taskStatus": @(self.taskStatus),
        @"updateTime": self.updateTime ?: @"",
    };
}
@end
