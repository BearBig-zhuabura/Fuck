//
//  WPMQTTClientUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/3/5.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN

// 和 Swift 枚举对齐
typedef NS_ENUM(NSInteger, WPOCMQTTConnectState) {
    WPOCMQTTConnectStateDisconnected = 0,
    WPOCMQTTConnectStateConnecting,
    WPOCMQTTConnected,
    WPOCMQTTConnectStateReconnecting
};

// QoS 等级（和 CocoaMQTT 对齐）
typedef NS_ENUM(NSInteger, WPMQTTQoSLevel) {
    WPMQTTQoSLevelAtMostOnce = 0,  // QoS 0
    WPMQTTQoSLevelAtLeastOnce = 1, // QoS 1
    WPMQTTQoSLevelExactlyOnce = 2  // QoS 2
};

@interface WPMQTTClientUtil : NSObject

/// 单例
+ (instancetype)sharedClient;

// MARK: - 配置属性
@property (nonatomic, copy) NSString *clientId;    // 客户端ID（必填）
@property (nonatomic, copy) NSString *host;        // 服务器地址
@property (nonatomic, assign) UInt16 port;         // WebSocket 端口
@property (nonatomic, copy) NSString *username;    // 用户名（可选）
@property (nonatomic, copy) NSString *password;    // 密码（可选）
@property (nonatomic, assign) UInt16 keepAlive;    // 保活间隔（默认30秒）
@property (nonatomic, copy) NSString *webSocketPath;// WebSocket 路径（默认 /mqtt）
@property (nonatomic, copy) NSString *deviceNo;    // 设备号（订阅用）
@property (nonatomic, copy) NSString *userNo;      // 用户号（订阅用）
@property (nonatomic, copy) NSString *region;      // 区域（订阅用）

// MARK: - 回调 Block
@property (nonatomic, copy) void(^onStateChanged)(WPOCMQTTConnectState state);
@property (nonatomic, copy) void(^onMessageReceived)(NSString *topic, NSString *message);
@property (nonatomic, copy) void(^onErrorOccurred)(NSError *error);

// MARK: - 核心方法
/// 连接 MQTT over WebSocket
- (void)connect;

/// 断开连接
- (void)disconnect;

/// 订阅主题
- (void)subscribeTopic:(NSString *)topic qos:(WPMQTTQoSLevel)qos;

/// 取消订阅
- (void)unsubscribeTopic:(NSString *)topic;

/// 发布消息
- (void)publishMessage:(NSString *)message toTopic:(NSString *)topic qos:(WPMQTTQoSLevel)qos;


@end

NS_ASSUME_NONNULL_END
