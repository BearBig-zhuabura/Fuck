//
//  CRDeviceItemModel.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/8.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CRDeviceItemModel : NSObject
@property(nonatomic, copy)NSString *BindTime;
@property(nonatomic, copy)NSString *BluetoothDid;
@property(nonatomic, copy)NSString *BluetoothSN;
@property(nonatomic, copy)NSString *DeviceName;
@property(nonatomic, assign)NSInteger DeviceType;
@property(nonatomic, assign)NSInteger ID;
@property(nonatomic, copy)NSString *MacAddress;
@property(nonatomic, assign)NSInteger MartUserID;
@property(nonatomic, assign)NSInteger State;
@end

NS_ASSUME_NONNULL_END
