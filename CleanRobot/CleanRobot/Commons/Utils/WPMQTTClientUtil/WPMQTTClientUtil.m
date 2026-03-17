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
{
    BOOL _isConnetMQTTSuccess;
    NSString *_methods;
    WPSendMQTTCallBack _resultCallback;
}
@property (nonatomic, strong) CocoaMQTTManager *swiftManager;
@end

@implementation WPMQTTClientUtil

#pragma 初始化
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
        _isConnetMQTTSuccess = NO;
        _resultCallback = nil;
        _methods = @"";
        NSString *userCode = WPGetUserDefaults(WP_UserCode);
        // 配置
        self.clientId = userCode;
        self.host = @"124.71.207.93";
        self.port = 9603;
        self.webSocketPath = @"/mqtt";
        // 绑定回调
        WPWeakSelf(self);
        self.swiftManager.onStateChanged = ^(WPMQTTConnectState state) {
            self->_isConnetMQTTSuccess = state == WPMQTTConnectStateConnected;
            if (weakself.onStateChanged) weakself.onStateChanged((WPOCMQTTConnectState)state);
        };
        self.swiftManager.onMessageReceived = ^(NSString *topic, NSString *message) {
            
            if ([topic containsString:@"/status/"]) {
                NSDictionary *baseInfo =  [weakself extractValueFromJsonString: message];
                WPLog(@"收到设备MQTT心跳数据---->%@",baseInfo);
                [weakself getDeviceIdFromTopic:topic data:baseInfo];
            }else if([topic containsString:@"/result/"]){
                NSDictionary *respond =  [WPParseDataUtil convertJsonStringToDictionary: message];
                WPStrongSelf(self);
                WPLog(@"收到发送指令为：（%@）的设备MQTT回复---->%@", strongself->_methods, respond);
                if (strongself->_resultCallback) {
                    strongself->_resultCallback(respond);
                }
            }
        };
        self.swiftManager.onErrorOccurred = ^(NSError *error) {
            if (weakself.onErrorOccurred) weakself.onErrorOccurred(error);
        };
    }
    return self;
}

///获取是否连接成功
- (BOOL)getMQTTIsConnectSuccess
{
    return _isConnetMQTTSuccess;
}

#pragma mark - Setters & Getters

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


#pragma mark - Public Methods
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

- (void)publishMessagePayload:(NSDictionary *)payload toTopic:(NSString *)topic qos:(WPMQTTQoSLevel)qos methods:(NSString *)methods result:(WPSendMQTTCallBack)result
{
    _resultCallback = result;
    _methods = methods;
    NSError *error = nil;
        NSData *jsonData = [NSJSONSerialization dataWithJSONObject:payload
                                                           options:0
                                                             error:&error];
    NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
    
    CocoaMQTTQoS swiftQoS = (CocoaMQTTQoS)qos;
    [self.swiftManager publishMessage:jsonString toTopic:topic qos:swiftQoS];
}


- (void)publishRTCCheckTimeMessageToTopic:(NSString *)topic
{
    NSDictionary *payload = @{
        @"method": @"action",
        @"id": [NSDate current13BitTimeStamp],
        @"params": @{
            @"siid": @(1),
            @"aiid": @(3),
            @"in": @[
                @{
                    @"rtc_time": [NSDate current10BitTimeStamp]
                }
            ]
        }
    };
    
    [self publishMessagePayload:payload toTopic:topic qos:WPMQTTQoSLevelAtMostOnce methods:@"rtc_time" result:^(NSDictionary * _Nonnull result) {
        
    }];
}


#pragma Private Methods

- (void)getDeviceIdFromTopic:(NSString*)topic data:(NSDictionary*)data
{
    NSString *deviceId = [WPParseDataUtil extractNumberFromPath:topic];
    [[WPFMDBUtil sharedManager] deviceInfoToModelWithData:data deviceId:deviceId];
}

/// 解析message JSON字符串，并提取value数组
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
    
    NSDictionary * dict = [WPParseDataUtil parseDeviceHeartDataWithInputData:valueArray];
    
    return dict;
}

@end
