//
//  CRAccessoriesModel.h
//  CleanRobot
//
//  Created by YJKJ on 2026/3/9.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CRAccessoriesModel : NSObject
/// 配件关联设备id
@property (nonatomic, copy) NSString *deviceId;
/// 设备SN码
@property (nonatomic, copy) NSString *deviceSN;
/// 配件名称
@property (nonatomic, copy) NSString *accessoriesName;
/// 配件图片
@property (nonatomic, copy) NSString *accessoriesImage;
/// 配件id
@property (nonatomic, copy) NSString *accessoriesId;
/// 配件SN码
@property (nonatomic, copy) NSString *accessoriesSN;
/// 配件类型
@property (nonatomic, copy) NSString *accessoriesType;
/// 状态
@property (nonatomic, assign) NSInteger status;
/// 更新时间
@property (nonatomic, copy) NSString *updateTime;

/// 将模型转为字典（用于数据库存储）
- (NSDictionary *)toDictionary;
@end

NS_ASSUME_NONNULL_END
