//
//  CRAccessoriesModel.m
//  CleanRobot
//
//  Created by YJKJ on 2026/3/9.
//

#import "CRAccessoriesModel.h"

@implementation CRAccessoriesModel
- (NSDictionary *)toDictionary
{
    return @{
        @"accessoriesName": self.accessoriesName ?: @"",
        @"accessoriesId": self.accessoriesId ?: @"",
        @"accessoriesSN": self.accessoriesSN ?: @"",
        @"accessoriesType": self.accessoriesType ?: @"",
        @"status": @(self.status),
        @"updateTime": self.updateTime ?: @"",
    };
}
@end
