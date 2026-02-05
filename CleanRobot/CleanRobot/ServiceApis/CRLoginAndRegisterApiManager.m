//
//  CRLoginAndRegisterApi.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/23.
//

#import "CRLoginAndRegisterApiManager.h"
#import "WPNetworkUtil.h"
@implementation CRLoginAndRegisterApiManager

+ (void)doRegisterBySMSEmailCodeWithParameters:(id)parameters result:(void (^)(NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance]requestWithMethod:WPNetworkRequestMethodPOST url:@"/mart/User/RegisterBySMSEmailCode" parameters:parameters isNeedToken:NO isNeedLoading:YES success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200)] && responseObject[@"Data"]) {
            result( @"1");
        }else{
            result(@"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@"9999");
    }];
}

+ (void)doLoginBySMSEmailPasswordWithParameters:(id)parameters result:(nonnull void (^)(NSDictionary * _Nonnull, NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance]requestWithMethod:WPNetworkRequestMethodPOST url:@"/mart/User/LoginBySMSEmailPassword" parameters:parameters isNeedToken:NO isNeedLoading:YES success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200)] && responseObject[@"Data"]) {
            result(responseObject[@"Data"], @"1");
        }else{
            result(@{@"Message":@"Request failed"}, @"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@{@"Message":@"Request failed"}, @"9999");
    }];
}

+ (void)doLoginBySMSEmailCodeWithParameters:(id)parameters result:(nonnull void (^)(NSDictionary * _Nonnull, NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance]requestWithMethod:WPNetworkRequestMethodPOST url:@"/mart/User/LoginBySMSEmailCode" parameters:parameters isNeedToken:NO isNeedLoading:YES success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200)] && responseObject[@"Data"]) {
            result(responseObject[@"Data"], @"1");
        }else{
            result(@{@"Message":@"Request failed"}, @"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@{@"Message":@"Request failed"}, @"9999");
    }];
}

@end
