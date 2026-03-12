//
//  WPMQTTClientUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/3/5.
//

#import "WPMQTTClientUtil.h"
#import "CleanRobot-Swift.h"
#import "WPParseDataUtil.h"
@interface WPMQTTClientUtil ()
@property (nonatomic, strong) CocoaMQTTManager *swiftManager;
@end

@implementation WPMQTTClientUtil

+ (instancetype)sharedClient
{
    static WPMQTTClientUtil *instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });
    return instance;
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        // 初始化Swift管理类
        self.swiftManager = [CocoaMQTTManager shared];
        
        NSString *userCode = WPGetUserDefaults(WP_UserCode);
        // 配置
        self.clientId = userCode;
        self.host = @"124.71.207.93";
        self.port = 9603;
        self.webSocketPath = @"/mqtt";
        self.userNo = userCode;
        self.region = @"cn";
        // 绑定回调
        WPWeakSelf(self);
        self.swiftManager.onStateChanged = ^(WPMQTTConnectState state) {
            if (weakself.onStateChanged) weakself.onStateChanged((WPOCMQTTConnectState)state);
        };
        self.swiftManager.onMessageReceived = ^(NSString *topic, NSString *message) {
            
            if ([topic isEqualToString:[NSString stringWithFormat:@"/status/%@/%@/%@/",weakself.deviceNo,userCode,weakself.region]]) {
                NSDictionary *baseInfo =  [weakself extractValueFromJsonString: message];
                WPLog(@"收到设备心跳数据---->%@",baseInfo);
            }else if([topic isEqualToString:[NSString stringWithFormat:@"/result/%@/%@/%@/",weakself.deviceNo,userCode,weakself.region]]){
                NSDictionary *respond =  [WPParseDataUtil convertJsonStringToDictionary: message];
                WPLog(@"收到发送指令回复---->%@",respond);
            }
//            if (weakself.onMessageReceived) weakself.onMessageReceived(topic, message);
        };
        self.swiftManager.onErrorOccurred = ^(NSError *error) {
            if (weakself.onErrorOccurred) weakself.onErrorOccurred(error);
        };
    }
    return self;
}

// MARK: - 配置属性映射
- (void)setClientId:(NSString *)clientId
{
    self.swiftManager.clientId = clientId;
}
- (NSString *)clientId
{
    return self.swiftManager.clientId;
}

- (void)setHost:(NSString *)host
{
    self.swiftManager.host = host;
}
- (NSString *)host
{
    return self.swiftManager.host;
}

- (void)setPort:(UInt16)port
{
    self.swiftManager.port = port;
}
- (UInt16)port
{
    return self.swiftManager.port;
}

- (void)setUsername:(NSString *)username
{
    self.swiftManager.username = username;
}
- (NSString *)username
{
    return self.swiftManager.username;
}

- (void)setPassword:(NSString *)password
{
    self.swiftManager.password = password;
}
- (NSString *)password
{
    return self.swiftManager.password;
}

- (void)setKeepAlive:(UInt16)keepAlive
{
    self.swiftManager.keepAlive = keepAlive;
}
- (UInt16)keepAlive
{
    return self.swiftManager.keepAlive;
}

- (void)setWebSocketPath:(NSString *)webSocketPath
{
    self.swiftManager.webSocketPath = webSocketPath;
}
- (NSString *)webSocketPath
{
    return self.swiftManager.webSocketPath;
}

- (void)setDeviceNo:(NSString *)deviceNo
{
    self.swiftManager.deviceNo = deviceNo;
}
- (NSString *)deviceNo
{
    return self.swiftManager.deviceNo;
}

- (void)setUserNo:(NSString *)userNo
{
    self.swiftManager.userNo = userNo;
}
- (NSString *)userNo
{
    return self.swiftManager.userNo;
}

- (void)setRegion:(NSString *)region
{
    self.swiftManager.region = region;
}
- (NSString *)region
{
    return self.swiftManager.region;
}

// MARK: - 核心方法实现
- (void)connect
{
    [self.swiftManager connect];
}

- (void)disconnect
{
    [self.swiftManager disconnect];
}

- (void)subscribeTopic:(NSString *)topic qos:(WPMQTTQoSLevel)qos
{
    CocoaMQTTQoS swiftQoS = (CocoaMQTTQoS)qos;
    [self.swiftManager subscribeTopic:topic qos:swiftQoS];
}

- (void)unsubscribeTopic:(NSString *)topic
{
    [self.swiftManager unsubscribeTopic:topic];
}

- (void)publishMessage:(NSString *)message toTopic:(NSString *)topic qos:(WPMQTTQoSLevel)qos
{
    CocoaMQTTQoS swiftQoS = (CocoaMQTTQoS)qos;
    [self.swiftManager publishMessage:message toTopic:topic qos:swiftQoS];
}


#pragma 解析message数据
/// 从指定JSON字符串中提取value数组
/// @param message 待解析的JSON字符串
/// @return（NSDictionary），失败返回nil
- (NSDictionary *)extractValueFromJsonString:(NSString *)message
{
    NSDictionary *rootDict = [WPParseDataUtil convertJsonStringToDictionary:message];
    if (!rootDict) {
        WPLog(@"根字典解析失败");
        return nil;
    }
    
    NSArray *paramsArray = rootDict[@"params"];
    if (![paramsArray isKindOfClass:[NSArray class]] || paramsArray.count == 0) {
        WPLog(@"params数组不存在或为空");
        return nil;
    }
    
    NSDictionary *firstParamDict = paramsArray.firstObject;
    if (![firstParamDict isKindOfClass:[NSDictionary class]]) {
        WPLog(@"params第一个元素不是字典");
        return nil;
    }
    
    NSArray *valueArray = firstParamDict[@"value"];
    if (![valueArray isKindOfClass:[NSArray class]]) {
        WPLog(@"value不存在或不是数组");
        return nil;
    }
    
    NSDictionary * dict = [WPParseDataUtil parseDeviceHeartDataWithValueArray:valueArray];
    
    return dict;
}

@end
