//
//  WPNetworkUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/11.
//

#import <Foundation/Foundation.h>
#import <AFNetworking/AFNetworking.h>

NS_ASSUME_NONNULL_BEGIN
// 网络请求类型
typedef NS_ENUM(NSInteger, WPNetworkRequestMethod) {
    WPNetworkRequestMethodGET = 0,
    WPNetworkRequestMethodPOST = 1,
    WPNetworkRequestMethodPUT = 2,
    WPNetworkRequestMethodDELETE = 3
};

// 网络错误类型
typedef NS_ENUM(NSInteger, WPRequestErrorType) {
    WPRequestErrorTypeNetwork = 0,    // 网络错误(无网/超时)
    WPRequestErrorTypeServer = 1,         // 服务器错误(5xx)
    WPRequestErrorTypeClient = 2,         // 客户端错误(4xx)
    WPRequestErrorTypeDataParse = 3,      // 数据解析错误
    WPRequestErrorTypeBusiness = 4       // 业务逻辑错误(如token失效)
};

// 错误拦截回调
typedef void(^WPErrorInterceptBlock)(NSError *error, WPRequestErrorType errorType);
// 请求成功回调
typedef void(^WPRequestSuccessBlock)(id responseObject);
// 请求失败回调
typedef void(^WPRequestFailureBlock)(NSError *error);
// 上传/下载进度回调
typedef void(^WPProgressBlock)(NSProgress *progress);
@interface WPNetworkUtil : NSObject
/// 全局错误拦截器（设置后所有请求错误都会触发）
@property (nonatomic, copy) WPErrorInterceptBlock errorInterceptBlock;

/// 获取单例对象
+ (instancetype)sharedInstance;

#pragma mark - 基础配置
/// 设置请求超时时间（默认30秒）
/// @param timeout 超时时间(秒)
- (void)setRequestTimeout:(NSTimeInterval)timeout;

/// 设置请求头
/// @param headers 请求头字典
- (void)setRequestHeaders:(NSDictionary <NSString *, NSString *> *)headers;

#pragma mark - 通用请求方法
/// 发送网络请求
/// @param method 请求方式
/// @param url 请求地址
/// @param parameters 请求参数
/// @param isNeedToken 是否需要token
/// @param isNeedLoading 是否需要显示loading
/// @param success 成功回调
/// @param failure 失败回调
- (NSURLSessionDataTask *)requestWithMethod:(WPNetworkRequestMethod)method
                                        url:(NSString *)url
                                 parameters:(id)parameters
                                isNeedToken:(BOOL)isNeedToken
                               isNeedLoading:(BOOL)isNeedLoading
                                    success:(WPRequestSuccessBlock)success
                                    failure:(WPRequestFailureBlock)failure;

/// 上传文件
/// @param url 请求地址
/// @param parameters 请求参数
/// @param fileData 文件数据
/// @param fileName 文件名
/// @param mimeType 文件类型
/// @param isNeedLoading 是否需要显示loading
/// @param progress 进度回调
/// @param success 成功回调
/// @param failure 失败回调
- (NSURLSessionDataTask *)uploadWithURL:(NSString *)url
                             parameters:(id)parameters
                               fileData:(NSData *)fileData
                               fileName:(NSString *)fileName
                               mimeType:(NSString *)mimeType
                              isNeedLoading:(BOOL)isNeedLoading
                               progress:(WPProgressBlock)progress
                                success:(WPRequestSuccessBlock)success
                                failure:(WPRequestFailureBlock)failure;

/// 下载文件
/// @param url 请求地址
/// @param savePath 文件保存路径
/// @param isNeedLoading 是否需要显示loading
/// @param progress 进度回调
/// @param success 成功回调
/// @param failure 失败回调
- (NSURLSessionDownloadTask *)downloadWithURL:(NSString *)url
                                     savePath:(NSString *)savePath
                                    isNeedLoading:(BOOL)isNeedLoading
                                     progress:(WPProgressBlock)progress
                                      success:(WPRequestSuccessBlock)success
                                      failure:(WPRequestFailureBlock)failure;

#pragma mark - 辅助方法
/// 取消所有请求
- (void)cancelAllRequests;

/// 取消指定URL的请求
/// @param url 请求地址
- (void)cancelRequestWithURL:(NSString *)url;

/// 检查网络状态
+ (BOOL)isNetworkAvailable;

@end

NS_ASSUME_NONNULL_END
