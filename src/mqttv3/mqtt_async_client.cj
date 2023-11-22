/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

public interface IMqttAsyncClient <: Resource {
    func connect(): IMqttToken

    func connect(options: MqttConnectOptions): IMqttToken

    func connect(userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func connect(options: MqttConnectOptions, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func disconnect(): IMqttToken

    func disconnect(quiesceTimeout: Duration): IMqttToken

    func disconnect(userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func disconnect(quiesceTimeout: Duration, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func disconnectForcibly(): Unit

    func disconnectForcibly(disconnectTimeout: Duration): Unit

    func disconnectForcibly(quiesceTimeout: Duration, disconnectTimeout: Duration): Unit

    func disconnectForcibly(quiesceTimeout: Duration, disconnectTimeout: Duration, sendDisconnectPacket: Bool): Unit

    func isConnected(): Bool

    func getClientId(): String

    func getServerURI(): String

    func publish(topic: String, payload: Array<Byte>, qos: Int64, retained: Bool): IMqttDeliveryToken

    func publish(
        topic: String,
        payload: Array<Byte>,
        qos: Int64,
        retained: Bool,
        userContext: ?Any,
        callback: ?IMqttActionListener
    ): IMqttDeliveryToken

    func publish(topic: String, message: MqttMessage): IMqttDeliveryToken

    func publish(topic: String, message: MqttMessage, userContext: ?Any, callback: ?IMqttActionListener): IMqttDeliveryToken

    func subscribe(topicFilter: String, qos: Int64): IMqttToken

    func subscribe(topicFilter: String, qos: Int64, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func subscribe(topicFilters: Array<String>, qos: Array<Int64>): IMqttToken

    func subscribe(topicFilters: Array<String>, qos: Array<Int64>, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func subscribe(
        topicFilter: String,
        qos: Int64,
        userContext: ?Any,
        callback: ?IMqttActionListener,
        messageListener: ?IMqttMessageListener
    ): IMqttToken

    func subscribe(topicFilter: String, qos: Int64, messageListener: ?IMqttMessageListener): IMqttToken

    func subscribe(topicFilters: Array<String>, qos: Array<Int64>, messageListeners: Array<?IMqttMessageListener>): IMqttToken

    func subscribe(
        topicFilters: Array<String>,
        qos: Array<Int64>,
        userContext: ?Any,
        callback: ?IMqttActionListener,
        messageListeners: Array<?IMqttMessageListener>
    ): IMqttToken

    func unsubscribe(topicFilter: String): IMqttToken

    func unsubscribe(topicFilters: Array<String>): IMqttToken

    func unsubscribe(topicFilter: String, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func unsubscribe(topicFilters: Array<String>, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func removeMessage(token: IMqttDeliveryToken): Bool

    func setCallback(callback: MqttCallback): Unit

    func getPendingDeliveryTokens(): Array<IMqttDeliveryToken>

    func setManualAcks(manualAcks: Bool): Unit

    func reconnect(): Unit

    func messageArrivedComplete(messageId: Int64, qos: Int64): Unit

    func setBufferOpts(bufferOpts: DisconnectedBufferOptions): Unit

    func getBufferedMessageCount(): Int64

    func getBufferedMessage(bufferIndex: Int64): MqttMessage

    func deleteBufferedMessage(bufferIndex: Int64): Unit

    func getInFlightMessageCount(): Int64

    func close(): Unit
}
