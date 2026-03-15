//
//  CRDeviceVersionItemModel.h
//  CleanRobot
//
//  Created by weaponChen on 2026/3/15.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CRDeviceVersionItemModel : NSObject
@property(nonatomic, copy)NSString *VersionName;
@property(nonatomic, copy)NSString *ProjectName;
@property(nonatomic, assign)NSInteger ReleaseDate;
@property(nonatomic, copy)NSString *ReleaseTime;
@property(nonatomic, copy)NSString *DownloadUrl;
@property(nonatomic, assign)BOOL IsBeta;
@property(nonatomic, assign)NSInteger BuildType;
@property(nonatomic, copy)NSString *BuildTypeStr;
@property(nonatomic, assign)NSInteger FileFormat;
@property(nonatomic, copy)NSString *FileFormatStr;
@property(nonatomic, assign)NSInteger MachineType;
@property(nonatomic, copy)NSString *MachineTypeStr;
@property(nonatomic, copy)NSString *Remark;
@property(nonatomic, copy)NSString *Md5Hash;
@end

NS_ASSUME_NONNULL_END
