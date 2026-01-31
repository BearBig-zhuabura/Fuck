//
//  WPApiUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/11.
//

#import "WPApiUtil.h"

static WPApiUtil *instance = nil;

@interface WPApiUtil ()
@end

@implementation WPApiUtil

+ (instancetype)sharedAppSetting
{
    return [[self alloc] init];
}

+ (id)allocWithZone:(struct _NSZone *)zone
{
    if(instance == nil){
        static dispatch_once_t onceToken;
        dispatch_once(&onceToken, ^{
            instance = [super allocWithZone:zone];
        });
    }
    return instance;
}

- (id)init
{
    if(instance == nil){
        static dispatch_once_t onceToken;
        dispatch_once(&onceToken, ^{
            instance = [super init];
        });
    }
    return instance;
}


- (NSString*)getDomainName
{
    NSString *defaultDomainName = WPGetUserDefaults(WP_DefaultDomainName);
    if ([defaultDomainName isEqualToString:@""] || defaultDomainName==nil) {
        return WPBaseUrl;
    }else{
        return defaultDomainName;
    }
    
}

- (NSString*)getImageDomainName
{
    NSString *defaultImageDomainName = WPGetUserDefaults(WP_DefaultImageDomainName);
    if ([defaultImageDomainName isEqualToString:@""] || defaultImageDomainName==nil) {
        return WPImageBaseUrl;
    }else{
        return defaultImageDomainName;
    }
}
@end
