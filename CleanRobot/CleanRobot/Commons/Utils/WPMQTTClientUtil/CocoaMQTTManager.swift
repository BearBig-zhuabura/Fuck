//
//  MQTTManager.swift
//  CleanRobot
//
//  Created by weaponChen on 2026/3/5.
//

import Foundation
import CocoaMQTT

// 方案1：移除 Sendable 协议（兼容低版本 Swift，且实际场景无并发风险）
@objc final class CocoaMQTTManager: NSObject {
    // 单例（主线程初始化，避免并发问题）
    @objc @MainActor static let shared = CocoaMQTTManager()
    private override init() {}
    
    // MARK: - 配置属性（解决 mutable Sendable 报错）
    @objc var clientId: String = ""          // 客户端ID（必填）
    @objc var host: String = ""              // 服务器地址
    @objc var port: UInt16 = 8883            // WebSocket 端口
    @objc var username: String?              // 用户名（可选）
    @objc var password: String?              // 密码（可选）
    @objc var keepAlive: UInt16 = 30         // 保活间隔（秒）
    @objc var webSocketPath: String = "/mqtt"// WebSocket 路径
    @objc var deviceNo: String = ""          // 设备号（订阅用）
    @objc var userNo: String = ""            // 用户号（订阅用）
    @objc var region: String = ""            // 区域（订阅用）
    
    // MARK: - 内部属性
    private var mqttClient: CocoaMQTT? // CocoaMQTT 核心对象
    private var reconnectTimer: Timer? // 重连定时器
    private var reconnectCount: Int = 0// 重连次数
    private let maxReconnectCount: Int = 10 // 最大重连次数
    
    // MARK: - 回调（OC 可调用的 block）
    @objc var onStateChanged: ((WPMQTTConnectState) -> Void)?
    @objc var onMessageReceived: ((String, String) -> Void)?
    @objc var onErrorOccurred: ((NSError) -> Void)?
    
    // MARK: - 对外方法
    /// 连接 MQTT over WebSocket
    @objc func connect() {
        // 1. 校验必填参数
        guard !clientId.isEmpty, !host.isEmpty else {
            let error = NSError(domain: "WPMQTTError", code: -1, userInfo: [NSLocalizedDescriptionKey: "host和clientId不能为空"])
            onErrorOccurred?(error)
            return
        }
        
        // 2. 断开旧连接
        disconnect()
        
        // 3. 更新状态
        updateState(.connecting)
        
        // 4. 配置 WebSocket Socket
        let wsUrl = "ws://\(host):\(port)\(webSocketPath)"

        let wsSocket = CocoaMQTTWebSocket(uri: webSocketPath)
        // 初始化 CocoaMQTT（正确构造方法）
        let mqtt = CocoaMQTT(
            clientID: clientId,
            host: host,
            port: port,
            socket: wsSocket
        )
        mqtt.username = username
        mqtt.password = password
        mqtt.keepAlive = keepAlive
        mqtt.cleanSession = true
        mqtt.delegate = self
        self.mqttClient = mqtt
        
        // 6. 发起连接
        print("[WPMQTT] 开始连接：clientId=\(clientId)，WebSocket URL=\(wsUrl)")
        _ = mqtt.connect()
    }
    
    /// 断开连接
    @objc func disconnect() {
        // 停止重连定时器
        stopReconnectTimer()
        
        // 断开 MQTT 连接
        mqttClient?.disconnect()
        mqttClient?.delegate = nil
        mqttClient = nil
        
        // 重置状态
        reconnectCount = 0
        updateState(.disconnected)
        print("[WPMQTT] 已断开连接")
    }
    
    /// 订阅主题
    @objc func subscribeTopic(_ topic: String, qos: CocoaMQTTQoS = .qos0) {
        guard !topic.isEmpty, mqttClient?.connState == .connected else {
            print("[WPMQTT] 订阅失败：主题为空或未连接")
            return
        }
        mqttClient?.subscribe(topic, qos: qos)
        print("[WPMQTT] 订阅主题：\(topic)（QoS：\(qos.rawValue)）")
    }
    
    /// 取消订阅
    @objc func unsubscribeTopic(_ topic: String) {
        guard !topic.isEmpty, mqttClient?.connState == .connected else {
            print("[WPMQTT] 取消订阅失败：主题为空或未连接")
            return
        }
        mqttClient?.unsubscribe(topic)
        print("[WPMQTT] 取消订阅主题：\(topic)")
    }
    
    /// 发布消息
    @objc func publishMessage(_ message: String, toTopic topic: String, qos: CocoaMQTTQoS = .qos0) {
        guard !message.isEmpty, !topic.isEmpty, mqttClient?.connState == .connected else {
            print("[WPMQTT] 发布失败：消息/主题为空或未连接")
            return
        }
        // 修复：publish 返回 Int?（messageId），判断非 nil 即为成功
        let messageId = mqttClient?.publish(topic, withString: message, qos: qos, retained: false)
        let success = messageId != nil
        if success {
            print("[WPMQTT] 发布消息到 \(topic)：\(message)")
        } else {
            let error = NSError(domain: "WPMQTTError", code: -3, userInfo: [NSLocalizedDescriptionKey: "发布消息失败"])
            onErrorOccurred?(error)
        }
    }
    
    ///重连逻辑
    private func startReconnectTimer() {
        guard reconnectCount < maxReconnectCount else {
            let error = NSError(domain: "WPMQTTError", code: -4, userInfo: [NSLocalizedDescriptionKey: "重连\(maxReconnectCount)次失败，停止重试"])
            onErrorOccurred?(error)
            return
        }
        
        stopReconnectTimer()
        let interval = 3.0 * Double(reconnectCount + 1)
        reconnectTimer = Timer.scheduledTimer(
            timeInterval: interval,
            target: self,
            selector: #selector(reconnectTimerFired),
            userInfo: nil,
            repeats: false
        )
        print("[WPMQTT] 第\(reconnectCount + 1)次重连将在\(interval)秒后执行")
    }

    @objc private func reconnectTimerFired() {
        reconnectCount += 1
        updateState(.reconnecting)
        connect()
        print("[WPMQTT] 第\(reconnectCount)次重连执行中...")
    }

    private func stopReconnectTimer() {
        reconnectTimer?.invalidate()
        reconnectTimer = nil
    }
    
    // MARK: - 状态更新
    private func updateState(_ state: WPMQTTConnectState) {
        onStateChanged?(state)
        switch state {
        case .connected: reconnectCount = 0; stopReconnectTimer()
        default: break
        }
    }
}

// MARK: - MQTT 连接状态枚举
@objc enum WPMQTTConnectState: Int {
    case disconnected = 0  // 未连接
    case connecting        // 连接中
    case connected         // 已连接
    case reconnecting      // 重连中
}

// MARK: - CocoaMQTTDelegate
extension CocoaMQTTManager: CocoaMQTTDelegate {
    func mqtt(_ mqtt: CocoaMQTT, didPublishMessage message: CocoaMQTTMessage, id: UInt16) {
        
    }
    
    func mqtt(_ mqtt: CocoaMQTT, didPublishAck id: UInt16) {
        
    }
    
    func mqtt(_ mqtt: CocoaMQTT, didReceiveMessage message: CocoaMQTTMessage, id: UInt16) {
        
    }
    
    func mqttDidPing(_ mqtt: CocoaMQTT) {
        
    }
    
    func mqttDidReceivePong(_ mqtt: CocoaMQTT) {
        
    }
    
    /// 连接成功回调
    func mqtt(_ mqtt: CocoaMQTT, didConnectAck ack: CocoaMQTTConnAck) {
        if ack == .accept {
            updateState(.connected)
            print("[WPMQTT] 连接成功（MQTT over WebSocket）")
            
            // 自动订阅指定主题
            guard !deviceNo.isEmpty, !userNo.isEmpty, !region.isEmpty else { return }
            let stopic = "/status/\(deviceNo)/\(userNo)/\(region)/"
            subscribeTopic(stopic)
            print("[WPMQTT] 自动订阅主题：\(stopic)")
            
            let rtopic = "/result/\(deviceNo)/\(userNo)/\(region)/"
            subscribeTopic(rtopic)
            print("[WPMQTT] 自动订阅主题：\(rtopic)")
        } else {
            updateState(.disconnected)
            let error = NSError(domain: "WPMQTTError", code: -5, userInfo: [NSLocalizedDescriptionKey: "连接被拒绝：\(ack.rawValue)"])
            onErrorOccurred?(error)
            startReconnectTimer()
        }
    }
    
    /// 接收消息回调（协议要求的正确方法：无 id 参数）
    func mqtt(_ mqtt: CocoaMQTT, didReceiveMessage message: CocoaMQTTMessage) {
        let topic = message.topic
        let msgStr = message.string ?? ""
        onMessageReceived?(topic, msgStr)
        print("[WPMQTT] 收到消息：\(topic) -> \(msgStr)")
    }
    
    /// 连接断开回调
    func mqttDidDisconnect(_ mqtt: CocoaMQTT, withError err: Error?) {
        updateState(.disconnected)
        if let error = err as NSError? {
            print("[WPMQTT] 连接断开：\(error.localizedDescription)")
            onErrorOccurred?(error)
            startReconnectTimer()
        } else {
            print("[WPMQTT] 连接正常断开")
        }
    }
    
    /// 订阅成功回调
    func mqtt(_ mqtt: CocoaMQTT, didSubscribeTopics success: NSDictionary, failed: [String]) {
        if !failed.isEmpty {
            let error = NSError(domain: "WPMQTTError", code: -6, userInfo: [NSLocalizedDescriptionKey: "订阅失败：\(failed.joined(separator: ","))"])
            onErrorOccurred?(error)
        }
    }
    
    /// 取消订阅成功回调
    func mqtt(_ mqtt: CocoaMQTT, didUnsubscribeTopics topics: [String]) {
        print("[WPMQTT] 取消订阅成功：\(topics.joined(separator: ","))")
    }
    
}



