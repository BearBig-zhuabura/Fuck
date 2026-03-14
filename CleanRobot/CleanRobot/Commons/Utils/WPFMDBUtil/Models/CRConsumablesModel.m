//
//  CRConsumablesModel.m
//  CleanRobot
//
//  Created by YJKJ on 2026/3/9.
//

#import "CRConsumablesModel.h"

@implementation CRConsumablesModel
- (NSDictionary *)toDictionary
{
    return @{
        @"deviceDid": self.deviceId ?: @"",
        @"deviceSN": self.deviceSN ?: @"",
        @"consumablesName": self.consumablesName ?: @"",
        @"consumablesImage": self.consumablesImage ?: @"",
        @"consumablesId": self.consumablesId ?: @"",
        @"consumablesSN": self.consumablesSN ?: @"",
        @"consumablesType": self.consumablesType ?: @"",
        @"status": @(self.status),
        @"lastReplacementTime": self.lastReplacementTime ?: @"",
        @"nextReplacementTime": self.nextReplacementTime ?: @"",
        @"updateTime": self.updateTime ?: @"",
    };
}
@end
