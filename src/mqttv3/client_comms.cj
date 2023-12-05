/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

/**
 * Handles client communications with the server. Sends and receives MQTT V3 messages.
 */
public class ClientComms {
    public func isConnected(): Bool {
        return false
    }

    public func isConnecting(): Bool {
        return false
    }

    public func shutdownConnection(_: ?MqttToken, _: ?MqttException): Unit {}

    public func isDisconnecting(): Bool {
        return false
    }
}
