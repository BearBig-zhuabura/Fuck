//
//  CRRegionItemModel.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/24.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CRRegionItemModel : NSObject
@property(nonatomic, copy)NSString *CountryCode;
@property(nonatomic, copy)NSString *CountryCodeAlpha3;
@property(nonatomic, copy)NSString *CountryNameEn;
@property(nonatomic, copy)NSString *CountryNameZh;
@property(nonatomic, assign)NSInteger ID;
@property(nonatomic, copy)NSString *PhoneCode;
@end

NS_ASSUME_NONNULL_END
