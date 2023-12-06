/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

/**
 * countingInputStream
 */
public class ClientState {
    protected func get(): ?MqttWireMessage {
        return None
    }

    protected func checkQuiesceLock(): Bool { return false }

    protected func notifyComplete(token: MqttToken): Unit {}
}
