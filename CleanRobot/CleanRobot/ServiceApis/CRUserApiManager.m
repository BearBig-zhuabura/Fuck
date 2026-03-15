//
//  CRUserApiManager.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/24.
//

#import "CRUserApiManager.h"
#import "WPNetworkUtil.h"
@implementation CRUserApiManager

+ (void)doGetMartUserInfoWithResult:(void (^)(NSDictionary * _Nonnull, NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance]requestWithMethod:WPNetworkRequestMethodGET url:@"/mart/User/GetMartUserInfo" parameters:@{} isNeedToken:YES isNeedLoading:NO success:^(id  _Nonnull responseObject) {
        if (responseObject[@"Data"]) {
            result(responseObject[@"Data"], @"1");
        }else{
            result(@{@"Message":@"Request failed"},@"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@{@"Message":@"Request failed"},@"9999");
    }];
}


+ (void)doResetPasswordWithParameters:(id)parameters result:(void (^)(NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance]requestWithMethod:WPNetworkRequestMethodGET url:@"/mart/User/ResetPassword" parameters:parameters isNeedToken:YES isNeedLoading:YES success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200) ] && responseObject[@"Data"]) {
            result(@"1");
        }else{
            result(@"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@"9999");
    }];
}

+ (void)doUpdateUserInfoWithParameters:(id)parameters result:(void (^)(NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance]requestWithMethod:WPNetworkRequestMethodPOST url:@"/mart/User/UpdateUserInfo" parameters:parameters isNeedToken:YES isNeedLoading:YES success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200) ] && responseObject[@"Data"]) {
            result(@"1");
        }else{
            result(@"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@"9999");
    }];
}

+ (void)doGetAccountDeletionWithResult:(void (^)(NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance]requestWithMethod:WPNetworkRequestMethodGET url:@"/mart/User/AccountDeletion" parameters:@{} isNeedToken:YES isNeedLoading:YES success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200) ] && responseObject[@"Data"]) {
            result(@"1");
        }else{
            result(@"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@"9999");
    }];
}

+ (void)doGetQueryDeviceBindingStatusWithParameters:(id)parameters result:(void (^)(NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance]requestWithMethod:WPNetworkRequestMethodGET url:@"/mart/User/QueryDeviceBindingStatus" parameters:parameters isNeedToken:YES isNeedLoading:NO success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200) ] && responseObject[@"Data"]) {
            result(@"1");
        }else{
            result(@"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@"9999");
    }];
}

+ (void)doBindBluetoothDeviceWithParameters:(id)parameters result:(void (^)(NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance]requestWithMethod:WPNetworkRequestMethodPOST url:@"/mart/User/BindBluetoothDevice" parameters:parameters isNeedToken:YES isNeedLoading:YES success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200) ]) {
            result(@"1");
        }else{
            result(@"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@"9999");
    }];
}

+ (void)doUnbindBluetoothDeviceWithParameters:(id)parameters result:(void (^)(NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance]requestWithMethod:WPNetworkRequestMethodPOST url:[NSString stringWithFormat:@"/mart/User/UnbindBluetoothDevice?did=%@",parameters[@"did"]] parameters:@{} isNeedToken:YES isNeedLoading:YES success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200)]) {
            result(@"1");
        }else{
            result(@"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@"9999");
    }];
}

+ (void)doGetBindListByMartUserIDResult:(void (^)(NSArray * _Nonnull, NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance] requestWithMethod:WPNetworkRequestMethodGET url:@"/mart/User/GetBindListByMartUserID" parameters:@{} isNeedToken:YES isNeedLoading:YES success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200)] && responseObject[@"Data"]) {
            result(responseObject[@"Data"], @"1");
        }else{
            result(@[], @"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@[], @"9999");
    }];
}

+ (void)doGetLatestWithParameters:(id)parameters result:(void (^)(NSDictionary *data, NSString * resultCode))result
{
    [[WPNetworkUtil sharedInstance] requestWithMethod:WPNetworkRequestMethodGET url:@"/imp/OTAFile/GetLatest" parameters:parameters isNeedToken:YES isNeedLoading:NO success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200)] && responseObject[@"Data"]) {
            result(responseObject[@"Data"], @"1");
        }else{
            result(@{}, @"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@{}, @"9999");
    }];
}

+ (void)doGetOTAVersionListResult:(void (^)(NSArray * _Nonnull, NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance] requestWithMethod:WPNetworkRequestMethodGET url:@"/mart/User/GetOTAVersionList" parameters:@{} isNeedToken:YES isNeedLoading:YES success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200)] && responseObject[@"Data"]) {
            result(responseObject[@"Data"], @"1");
        }else{
            result(@[], @"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@[], @"9999");
    }];
}

@end
