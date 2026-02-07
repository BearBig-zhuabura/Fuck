//
//  CRCommonApiManager.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/23.
//

#import "CRCommonApiManager.h"
#import "WPNetworkUtil.h"

@implementation CRCommonApiManager

+ (void)doGetCountrySelectListWithResult:(void (^)(NSDictionary * _Nonnull, NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance] requestWithMethod:WPNetworkRequestMethodGET url:@"/plugin/Country/GetCountrySelect" parameters:@{} isNeedToken:NO isNeedLoading:YES success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200)] && responseObject[@"Data"]) {
            result(responseObject[@"Data"], @"1");
        }else{
            result(@{@"Message":@"Request failed"}, @"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@{@"Message":@"Request failed"}, @"9999");
    }];
}

+ (void)doGetSendEmailCodeWithParameters:(id)parameters result:(void (^)(NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance] requestWithMethod:WPNetworkRequestMethodGET url:@"/mart/User/SendEmail" parameters:parameters isNeedToken:NO isNeedLoading:NO success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200)] && responseObject[@"Data"]) {
            result(@"1");
        }else{
            result(@"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@"9999");
    }];
}

+ (void)doGetValidateEmailVerificationCodeWithParameters:(id)parameters result:(void (^)(NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance] requestWithMethod:WPNetworkRequestMethodGET url:@"/mart/User/ValidateEmailVerificationCode" parameters:parameters isNeedToken:NO isNeedLoading:NO success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200)] && responseObject[@"Data"]) {
            result(@"1");
        }else{
            result(@"9999");
        }
    } failure:^(NSError * _Nonnull error) {
        result(@"9999");
    }];
}

+ (void)doUploadFileWithParameters:(id)parameters images:(nonnull NSArray<UIImage *> *)images videos:(nonnull NSArray *)videos fileName:(nonnull NSString *)fileName result:(nonnull void (^)(NSDictionary * _Nonnull, NSString * _Nonnull))result
{
    [[WPNetworkUtil sharedInstance] uploadWithURL:@"/sys/Unit/PostFile" parameters:parameters images:images videos:videos fileName:fileName isNeedLoading:YES progress:^(NSProgress * _Nonnull progress) {
        
    } success:^(id  _Nonnull responseObject) {
        if ([responseObject[@"Code"] isEqual:@(200)]) {
            result(responseObject[@"Data"],@"1");
        }else{
            result(@{@"Message":@"Request failed"},@"9999");
        }
        
    } failure:^(NSError * _Nonnull error) {
        result(@{@"Message":@"Request failed"},@"9999");
    }];
}

@end
