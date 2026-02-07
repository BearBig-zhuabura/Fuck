//
//  WPApiUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/11.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface WPApiUtil : NSObject
+ (instancetype)sharedAppSetting;
- (NSString*)getDomainName;
- (NSString*)getImageDomainName;
@end

NS_ASSUME_NONNULL_END
