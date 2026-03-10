//
//  WPMQTTClientUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/3/5.
//

#import "WPMQTTClientUtil.h"
#import "CleanRobot-Swift.h"
@interface WPMQTTClientUtil ()
@property (nonatomic, strong) CocoaMQTTManager *swiftManager; // 持有 Swift 核心类
@end

@implementation WPMQTTClientUtil

+ (instancetype)sharedClient {
    static WPMQTTClientUtil *instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        // 初始化 Swift 核心类
        self.swiftManager = [CocoaMQTTManager shared];
        
        NSString *userCode = WPGetUserDefaults(WP_UserCode);
        // 核心配置
        self.clientId = userCode;
        self.host = @"124.71.207.93";
        self.port = 9603;
        self.webSocketPath = @"/mqtt";
        self.userNo = userCode;
        self.region = @"cn";
        // 绑定回调
        __weak typeof(self) weakSelf = self;
        self.swiftManager.onStateChanged = ^(WPMQTTConnectState state) {
            if (weakSelf.onStateChanged) weakSelf.onStateChanged((WPOCMQTTConnectState)state);
        };
        self.swiftManager.onMessageReceived = ^(NSString *topic, NSString *message) {
            if (weakSelf.onMessageReceived) weakSelf.onMessageReceived(topic, message);
        };
        self.swiftManager.onErrorOccurred = ^(NSError *error) {
            if (weakSelf.onErrorOccurred) weakSelf.onErrorOccurred(error);
        };
    }
    return self;
}

// MARK: - 配置属性映射
- (void)setClientId:(NSString *)clientId {
    self.swiftManager.clientId = clientId;
}
- (NSString *)clientId {
    return self.swiftManager.clientId;
}

- (void)setHost:(NSString *)host {
    self.swiftManager.host = host;
}
- (NSString *)host {
    return self.swiftManager.host;
}

- (void)setPort:(UInt16)port {
    self.swiftManager.port = port;
}
- (UInt16)port {
    return self.swiftManager.port;
}

- (void)setUsername:(NSString *)username {
    self.swiftManager.username = username;
}
- (NSString *)username {
    return self.swiftManager.username;
}

- (void)setPassword:(NSString *)password {
    self.swiftManager.password = password;
}
- (NSString *)password {
    return self.swiftManager.password;
}

- (void)setKeepAlive:(UInt16)keepAlive {
    self.swiftManager.keepAlive = keepAlive;
}
- (UInt16)keepAlive {
    return self.swiftManager.keepAlive;
}

- (void)setWebSocketPath:(NSString *)webSocketPath {
    self.swiftManager.webSocketPath = webSocketPath;
}
- (NSString *)webSocketPath {
    return self.swiftManager.webSocketPath;
}

- (void)setDeviceNo:(NSString *)deviceNo {
    self.swiftManager.deviceNo = deviceNo;
}
- (NSString *)deviceNo {
    return self.swiftManager.deviceNo;
}

- (void)setUserNo:(NSString *)userNo {
    self.swiftManager.userNo = userNo;
}
- (NSString *)userNo {
    return self.swiftManager.userNo;
}

- (void)setRegion:(NSString *)region {
    self.swiftManager.region = region;
}
- (NSString *)region {
    return self.swiftManager.region;
}

// MARK: - 核心方法实现
- (void)connect {
    [self.swiftManager connect];
}

- (void)disconnect {
    [self.swiftManager disconnect];
}

- (void)subscribeTopic:(NSString *)topic qos:(WPMQTTQoSLevel)qos {
    // 映射 QoS 等级
    CocoaMQTTQoS swiftQoS = (CocoaMQTTQoS)qos;
    [self.swiftManager subscribeTopic:topic qos:swiftQoS];
}

- (void)unsubscribeTopic:(NSString *)topic {
    [self.swiftManager unsubscribeTopic:topic];
}

- (void)publishMessage:(NSString *)message toTopic:(NSString *)topic qos:(WPMQTTQoSLevel)qos {
    CocoaMQTTQoS swiftQoS = (CocoaMQTTQoS)qos;
    [self.swiftManager publishMessage:message toTopic:topic qos:swiftQoS];
}

@end
