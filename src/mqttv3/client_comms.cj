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
    
    public func notifyConnect(): Unit {}

    func internalSend(_: MqttWireMessage, _: MqttToken): Unit {}

    protected func deliveryComplete(msg: MqttPublish): Unit {}

    protected func deliveryComplete(messageId: Int64): Unit {}

    public func setNetworkModuleIndex(index: Int64): Unit {}

    public func getNetworkModuleIndex(): Int64 { return 0 }

    public func getKeepAlive(): Duration { return Duration.second }

    public func checkForActivity(): ?MqttToken { return Option<MqttToken>.None}

    public func connect(_: MqttConnectOptions, _: MqttToken): Unit {}

    public func getNetworkModules(): Array<NetworkModule> {return Array<NetworkModule>()}

    public func sendNoWait(message: MqttWireMessage, token: MqttToken): Unit {}

    public func connectComplete(cack: MqttConnack, mex: ?MqttException): Unit {}
}
