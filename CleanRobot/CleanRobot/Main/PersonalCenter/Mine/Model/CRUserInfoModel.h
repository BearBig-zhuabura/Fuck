//
//  CRUserInfoModel.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/24.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CRUserInfoModel : NSObject
@property(nonatomic, assign)NSInteger ID;
@property(nonatomic, assign)NSInteger CountryID;
@property(nonatomic, copy)NSString *Email;
@property(nonatomic, copy)NSString *Key;
@property(nonatomic, copy)NSString *UserCode;
@property(nonatomic, copy)NSString *NiciName;
@property(nonatomic, copy)NSString *HeadImage;
@property(nonatomic, assign)NSInteger Port;
@end

NS_ASSUME_NONNULL_END
