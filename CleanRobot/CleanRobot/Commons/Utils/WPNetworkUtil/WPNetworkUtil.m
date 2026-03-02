//
//  WPNetworkUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/11.
//
#define APIURLStringConnect(a)  [NSString stringWithFormat:@"%@%@",[[WPApiUtil sharedAppSetting] getDomainName],a]
#import "WPNetworkUtil.h"
#import "WPApiUtil.h"
#import "WPKeyWindowManager.h"
@interface WPNetworkUtil ()
@property (nonatomic, strong) AFHTTPSessionManager *sessionManager;
@property (nonatomic, assign) NSTimeInterval timeoutInterval;
// 添加loading管理，确保多个请求时loading不会重复显示和隐藏
@property (nonatomic, assign) NSInteger loadingRequestCount;
@end
@implementation WPNetworkUtil

#pragma mark - 单例实现
+ (instancetype)sharedInstance {
    static WPNetworkUtil *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
        [instance setupDefaultConfig];
    });
    return instance;
}

- (instancetype)init {
    if (self = [super init]) {
        _sessionManager = [AFHTTPSessionManager manager];
        // 默认配置
        _timeoutInterval = 30.0f;
        _loadingRequestCount = 0;
    }
    return self;
}

#pragma mark - 初始化配置
- (void)setupDefaultConfig {
    // 设置JSON解析器 可接收的数据类型
    self.sessionManager.responseSerializer = [AFJSONResponseSerializer serializer];
    self.sessionManager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/json", @"text/javascript", @"text/html", @"text/plain", @"application/xml", @"text/xml", @"*/*", nil];
    
    //设置传递数据类型
    //@"application/x-www-form-urlencoded"
    //@"application/json"
    //@"multipart/form-data"
    [self.sessionManager.requestSerializer setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
        
    AFSecurityPolicy *securityPolicy = [AFSecurityPolicy policyWithPinningMode:AFSSLPinningModeNone];
    [securityPolicy setValidatesDomainName:YES];
    self.sessionManager.securityPolicy = securityPolicy;
    
    // 设置请求序列化器
    self.sessionManager.requestSerializer = [AFJSONRequestSerializer serializer];
    
    // 开启网络状态监测
    [[AFNetworkReachabilityManager sharedManager] startMonitoring];
}

#pragma mark - 基础配置
- (void)setRequestTimeout:(NSTimeInterval)timeout {
    self.timeoutInterval = timeout;
    self.sessionManager.requestSerializer.timeoutInterval = timeout;
}

- (void)setRequestHeaders:(NSDictionary<NSString *,NSString *> *)headers {
    if (!headers || headers.count == 0) return;
    
    [headers enumerateKeysAndObjectsUsingBlock:^(NSString * _Nonnull key, NSString * _Nonnull obj, BOOL * _Nonnull stop) {
        [self.sessionManager.requestSerializer setValue:obj forHTTPHeaderField:key];
    }];
}

#pragma mark - Loading管理辅助方法
// 显示loading
- (void)showLoading {
    @synchronized(self) {
        self.loadingRequestCount++;
        if (self.loadingRequestCount == 1) {
            // 确保在主线程显示loading
            dispatch_async(dispatch_get_main_queue(), ^{  
                [MBProgressHUD showHUDwithMessage:@""];
            });
        }
    }
}

// 隐藏loading
- (void)hideLoading {
    @synchronized(self) {
        if (self.loadingRequestCount > 0) {
            self.loadingRequestCount--;
            if (self.loadingRequestCount == 0) {
                // 确保在主线程隐藏loading
                dispatch_async(dispatch_get_main_queue(), ^{ 
                    [MBProgressHUD hideRequestHUD];
                });
            }
        }
    }
}

#pragma mark - 通用请求方法
- (NSURLSessionDataTask *)requestWithMethod:(WPNetworkRequestMethod)method
                                        url:(NSString *)url
                                 parameters:(id)parameters
                                isNeedToken:(BOOL)isNeedToken
                               isNeedLoading:(BOOL)isNeedLoading
                                    success:(WPRequestSuccessBlock)success
                                    failure:(WPRequestFailureBlock)failure
{
    //接口完整地址
    NSString *uri = APIURLStringConnect(url);
    
    // 如果需要loading，显示loading
    if (isNeedLoading) {
        [self showLoading];
    }
    
    // 检查网络
//    if (![WPNetworkUtil isNetworkAvailable]) {
//        NSError *error = [NSError errorWithDomain:uri code:-1009 userInfo:@{NSLocalizedDescriptionKey:@"网络不可用，请检查网络设置"}];
//        [self handleError:error uri:@"" failure:failure];
//        if (isNeedLoading) {
//            [self hideLoading];
//        }
//        return nil;
//    }
    
    // 配置超时时间
    self.sessionManager.requestSerializer.timeoutInterval = self.timeoutInterval;
    NSDictionary *headers = nil;
    // 是否需要token
    if (isNeedToken) {
        NSString *token = WPGetUserDefaults(WP_Token);
        NSString *tokenType = WPGetUserDefaults(WP_Token_Type);
        headers = @{
            @"Authorization":[NSString stringWithFormat:@"%@ %@",tokenType,token]
        };
//        [self.sessionManager.requestSerializer setValue:[NSString stringWithFormat:@"%@ %@",tokenType,token] forHTTPHeaderField:@"Authorization"];
    }
    
    // 发送请求
    NSURLSessionDataTask *task = nil;
    
    WPLog(@"\n\n=======================Request Start=======================\n\n%@\n\n=======================Request Param=======================\n\n%@\n===========================================================\n\n=======================Request header======================\n\n%@\n===========================================================\n\n",uri,parameters,headers);
    
    // 重新定义success和failure回调，确保在请求结束时隐藏loading
    WPRequestSuccessBlock wrappedSuccess = ^(id responseObject) {
        if (isNeedLoading) {
            [self hideLoading];
        }
        if (success) {
            success(responseObject);
        }
    };
    
    WPRequestFailureBlock wrappedFailure = ^(NSError *error) {
        if (isNeedLoading) {
            [self hideLoading];
        }
        if (failure) {
            failure(error);
        }
    };
    
    switch (method) {
        case WPNetworkRequestMethodGET:
            {
                task = [self.sessionManager GET:uri parameters:parameters headers:headers progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
                    [self handleResponse:responseObject uri:uri success:wrappedSuccess];
                } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
                    [self handleError:error uri:uri failure:wrappedFailure];
                }];
            }
            break;
            
        case WPNetworkRequestMethodPOST:
            {
                task = [self.sessionManager POST:uri parameters:parameters headers:headers progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
                    [self handleResponse:responseObject uri:uri success:wrappedSuccess];
                } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
                    [self handleError:error uri:uri failure:wrappedFailure];
                }];
            }
            break;
            
        case WPNetworkRequestMethodPUT:
            {
                task = [self.sessionManager PUT:uri parameters:parameters headers:headers success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
                    [self handleResponse:responseObject uri:uri success:wrappedSuccess];
                } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
                    [self handleError:error uri:uri failure:wrappedFailure];
                }];
            }
            break;
            
        case WPNetworkRequestMethodDELETE:
            {
                task = [self.sessionManager DELETE:uri parameters:parameters headers:headers success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
                    [self handleResponse:responseObject uri:uri success:wrappedSuccess];
                } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
                    [self handleError:error uri:uri failure:wrappedFailure];
                }];
            }
            break;
    }
    
    return task;
}

#pragma mark - 上传/下载
- (NSURLSessionDataTask *)uploadWithURL:(NSString *)url parameters:(id)parameters images:(NSArray<UIImage *> *)images videos:(NSArray *)videos fileName:(NSString *)fileName isNeedLoading:(BOOL)isNeedLoading progress:(WPProgressBlock)progress success:(WPRequestSuccessBlock)success failure:(WPRequestFailureBlock)failure
{
    //接口完整地址
    NSString *uri = APIURLStringConnect(url);
    
    // 如果需要loading，显示loading
    if (isNeedLoading) {
        [self showLoading];
    }
    
    
    // 包装success和failure回调，确保在请求结束时隐藏loading
    WPRequestSuccessBlock wrappedSuccess = ^(id responseObject) {
        [self hideLoading];
        if (success) {
            success(responseObject);
        }
    };
    
    WPRequestFailureBlock wrappedFailure = ^(NSError *error) {
        if (isNeedLoading) {
            [self hideLoading];
        }
        if (failure) {
            failure(error);
        }
    };
    
    // 配置超时时间
    self.sessionManager.requestSerializer.timeoutInterval = 60;
    NSString *token = WPGetUserDefaults(WP_Token);
    NSString *tokenType = WPGetUserDefaults(WP_Token_Type);
    NSDictionary *headers = @{
        @"Authorization":[NSString stringWithFormat:@"%@ %@",tokenType,token],
    };
    
    WPLog(@"\n\n=======================Request Start=======================\n\n%@\n\n=======================Request Param=======================\n\n%@\n=======================Request Images=======================\n\n%@\n\n=======================Request Videos=======================\n\n%@\n\n=======================Request header======================\n\n%@\n===========================================================\n\n",uri,parameters,images,videos,headers);
    
    NSURLSessionDataTask *task = [self.sessionManager POST:uri parameters:nil headers:headers constructingBodyWithBlock:^(id<AFMultipartFormData>  _Nonnull formData) {
        if (images.count > 0) {
            for (int i = 0; i < images.count; i++) {
                UIImage *image = images[i];
                NSData *imageData = UIImageJPEGRepresentation(image, 0.9);
                NSString *_fileName = [NSString stringWithFormat:@"%@-%@.jpg",fileName,[self getNowTimeTimestamp]];
                [formData appendPartWithFileData:imageData name:@"file" fileName:_fileName mimeType:@"image/jpeg"];
            }
        }
        if(videos.count > 0){
            NSString *pathurl = [NSString stringWithFormat:@"%@",videos.firstObject];
            NSURL *pathUrl = [NSURL URLWithString:pathurl];
            NSData *videoData = [NSData dataWithContentsOfURL:[NSURL fileURLWithPath:pathUrl.path]];
            NSString *_fileName = [NSString stringWithFormat:@"%@-%@.mp4",fileName,[self getNowTimeTimestamp]];
            [formData appendPartWithFileData:videoData name:@"file" fileName:_fileName mimeType:@"video/mp4"];
        }
    } progress:^(NSProgress * _Nonnull uploadProgress) {
        if (progress) {
            progress(uploadProgress);
        }
    } success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        [self handleResponse:responseObject uri:uri success:wrappedSuccess];
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        [self handleError:error uri:uri failure:wrappedFailure];
    }];
    
    return task;
}

- (NSURLSessionDownloadTask *)downloadWithURL:(NSString *)url
                                     savePath:(NSString *)savePath
                                     isNeedLoading:(BOOL)isNeedLoading
                                     progress:(WPProgressBlock)progress
                                      success:(WPRequestSuccessBlock)success
                                      failure:(WPRequestFailureBlock)failure
{
    //接口完整地址
    NSString *uri = APIURLStringConnect(url);
    
    // 如果需要loading，显示loading
    if (isNeedLoading) {
        [self showLoading];
    }
    
    // 包装success和failure回调，确保在请求结束时隐藏loading
    WPRequestSuccessBlock wrappedSuccess = ^(id responseObject) {
        if (isNeedLoading) {
            [self hideLoading];
        }
        if (success) {
            success(responseObject);
        }
    };
    
    WPRequestFailureBlock wrappedFailure = ^(NSError *error) {
        if (isNeedLoading) {
            [self hideLoading];
        }
        if (failure) {
            failure(error);
        }
    };
    
    NSURLRequest *request = [NSURLRequest requestWithURL:[NSURL URLWithString:uri]];
    NSURLSessionDownloadTask *task = [self.sessionManager downloadTaskWithRequest:request progress:^(NSProgress * _Nonnull downloadProgress) {
        if (progress) {
            progress(downloadProgress);
        }
    } destination:^NSURL * _Nonnull(NSURL * _Nonnull targetPath, NSURLResponse * _Nonnull response) {
        return [NSURL fileURLWithPath:savePath];
    } completionHandler:^(NSURLResponse * _Nonnull response, NSURL * _Nullable filePath, NSError * _Nullable error) {
        if (error) {
            [self handleError:error uri:uri failure:wrappedFailure];
        } else {
            wrappedSuccess(filePath);
        }
    }];
    
    [task resume];
    return task;
}

#pragma mark - 响应处理
- (void)handleResponse:(id)responseObject uri:(NSString*)uri success:(WPRequestSuccessBlock)success
{
    // 这里可以统一处理响应数据，比如：
    // 1. 检查返回码是否为成功状态
    // 2. 剥离通用返回结构，只返回业务数据
    // 3. 处理token过期等通用业务逻辑
    WPLog(@"\n\n==========================Respond==========================\n\nURI=%@\n\n===========================================================\n\nRespond=%@\n===========================================================\n\n",uri,responseObject);
    if ([responseObject isKindOfClass:[NSDictionary class]]) {
        NSInteger code = [responseObject[@"Code"] integerValue];
        if (code == 200) {
            if (success) {
                success(responseObject);
            }
        } else {
            // 业务错误，包装成NSError
            NSError *error = [NSError errorWithDomain:@"CR"
                                                code:code
                                            userInfo:@{NSLocalizedDescriptionKey:responseObject[@"Message"] ?: [[WPLanguageUtil sharedManager]localizedStringForKey:@"requestFailed"]}];
            [self handleError:error uri:uri failure:nil];
        }
    } else {
        if (success) {
            success(responseObject);
        }
    }
}

#pragma mark - 错误处理
- (void)handleError:(NSError *)error uri:(NSString*)uri failure:(WPRequestFailureBlock)failure
{
    WPRequestErrorType errorType = WPRequestErrorTypeNetwork;
    
    // 解析服务器返回的错误信息
    NSString *errorMessage = [[WPLanguageUtil sharedManager]localizedStringForKey:@"requestFailed"];
    NSInteger errorCode = error.code;
    NSDictionary *errorDict;
    NSData *errorData = error.userInfo[@"com.alamofire.serialization.response.error.data"];
    if (errorData) {
        // 将data转成JSON字典
        NSError *jsonError;
        errorDict = [NSJSONSerialization JSONObjectWithData:errorData options:0 error:&jsonError];
        if (!jsonError && errorDict) {
            // 提取自定义错误信息和错误码
            NSDictionary *errorInfo = errorDict[@"Error"];
            if (errorInfo && errorInfo[@"Message"]) {
                errorMessage = errorInfo[@"Message"]?:@"Request failed";
            }
            if (errorDict[@"Code"]) {
                errorCode = [errorDict[@"Code"] integerValue];
            }
        }
    }
    
    WPLog(@"\n\n=======================Request Error=======================\n\nURI=%@\n\n===========================================================\n\nError=%@\n===========================================================\n\n",uri,errorDict);
    
    // 全局错误拦截
    if (self.errorInterceptBlock) {
        self.errorInterceptBlock(error, errorType);
    }
    
    // 单个请求的失败回调
    if (failure) {
        failure(error);
    }
    
    // 分类错误类型
    if (error.code == NSURLErrorNotConnectedToInternet || error.code == NSURLErrorTimedOut) {
        errorType = WPRequestErrorTypeNetwork;
        errorMessage = [[WPLanguageUtil sharedManager]localizedStringForKey:@"networkError"];
    } else if (error.domain == AFURLResponseSerializationErrorDomain) {
        errorType = WPRequestErrorTypeDataParse;
    } else if (error.code >= 400 && error.code < 500) {
        errorType = WPRequestErrorTypeClient;
    } else if (error.code >= 500 && error.code < 600) {
        errorType = WPRequestErrorTypeServer;
        errorMessage = [[WPLanguageUtil sharedManager]localizedStringForKey:@"serveError"];
    } else if ([error.domain isEqualToString:@"CR"]) {
        errorType = WPRequestErrorTypeBusiness;
        errorMessage = error.userInfo[@"Message"]?:[[WPLanguageUtil sharedManager]localizedStringForKey:@"requestFailed"];
    }
    
    if (errorCode == 401) {
        [[WPKeyWindowManager sharedWindow] showLoginView:self];
    }
    
    // 使用延迟确保loading完全隐藏后再显示错误信息
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [MBProgressHUD showTips:errorMessage];
    });
    
    
}

#pragma mark - 辅助方法
//取当前时间戳
- (NSString *)getNowTimeTimestamp
{
    NSDate *datenow = [NSDate date];
    NSString *timeSp = [NSString stringWithFormat:@"%ld", (long)[datenow timeIntervalSince1970]];
    return timeSp;
}
- (void)cancelAllRequests
{
    [self.sessionManager.tasks enumerateObjectsUsingBlock:^(NSURLSessionTask * _Nonnull task, NSUInteger idx, BOOL * _Nonnull stop){
        [task cancel];
    }];
}

- (void)cancelRequestWithURL:(NSString *)url
{
    [self.sessionManager.tasks enumerateObjectsUsingBlock:^(NSURLSessionTask * _Nonnull task, NSUInteger idx, BOOL * _Nonnull stop){
        if ([task.currentRequest.URL.absoluteString containsString:url]) {
            [task cancel];
        }
    }];
}

+ (BOOL)isNetworkAvailable
{
    return [AFNetworkReachabilityManager sharedManager].reachable;
}

@end
