/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

public open class MqttMessage <: ToString {
    private var mutable: Bool = true

    private var payload: Array<UInt8>

    private var qos: Int64 = 1

    private var retained: Bool = false

    private var dup: Bool = false

    private var messageId: Int64 = 0

    public static func validateQos(qos: Int64): Unit {
        if ((qos < 0) || (qos > 2)) {
            throw IllegalArgumentException("invalid qos: ${qos}, qos should be 0,1,2")
        }
    }

    public init() {
        this.payload = EMPTY_BYTE_ARRAY
    }

    public init(payload: Array<UInt8>) {
        this.payload = payload.clone()
    }

    public func getPayload(): Array<UInt8> {
        return payload
    }

    public func clearPayload(): Unit {
        checkMutable()
        this.payload = EMPTY_BYTE_ARRAY
    }

    public func setPayload(payload: Array<UInt8>): Unit {
        checkMutable()
        this.payload = payload.clone()
    }

    public func isRetained(): Bool {
        return retained
    }

    public func setRetained(retained: Bool): Unit {
        checkMutable()
        this.retained = retained
    }

    public func getQos(): Int64 {
        return qos
    }

    public func setQos(qos: Int64): Unit {
        checkMutable()
        validateQos(qos)
        this.qos = qos
    }

    public func toString(): String {
        return String.fromUtf8(payload)
    }

    protected func setMutable(mutable: Bool): Unit {
        this.mutable = mutable
    }

    protected func checkMutable(): Unit {
        if (!mutable) {
            throw IllegalStateException()
        }
    }

    protected open func setDuplicate(dup: Bool): Unit {
        this.dup = dup
    }

    public func isDuplicate(): Bool {
        this.dup
    }

    public func setId(messageId: Int64): Unit {
        this.messageId = messageId
    }

    public func getId(): Int64 {
        return messageId
    }
}

public class MqttReceivedMessage <: MqttMessage {
    public func setMessageId(msgId: Int64): Unit {
        super.setId(msgId)
    }

    public func getMessageId(): Int64 {
        return super.getId()
    }

    // This method exists here to get around the protected visibility of the
    // super class method.
    public func setDuplicate(value: Bool): Unit {
        super.setDuplicate(value)
    }
}
