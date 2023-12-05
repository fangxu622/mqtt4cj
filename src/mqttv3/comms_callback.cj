/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

public interface IDiscardedBufferMessageCallback {
    func messageDiscarded(message: MqttWireMessage): Unit
}

public interface IDisconnectedBufferCallback {
    func publishBufferedMessage(bufferedMessage: BufferedMessage): Unit
}
