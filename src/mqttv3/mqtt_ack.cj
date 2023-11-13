/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */

package mqttv3

/**
 * Abstract super-class of all acknowledgement messages.
 */
public abstract class MqttAck <: MqttWireMessage {
    public init(ackType: UInt8) {
        super(ackType)
    }

    protected func getMessageInfo(): UInt8 {
        return 0
    }

    public open func toString(): String {
        return super.toString() + " msgId ${msgId}"
    }
}

/**
 * MqttConnack
 */
public class MqttConnack <: MqttAck {
    public static let KEY: String = "Con"

    private var returnCode: Int64

    private var sessionPresent: Bool

    public init(variableHeader: Array<UInt8>) {
        super(MqttWireMessage.MESSAGE_TYPE_CONNACK)
        if (variableHeader.size < 2) {
            throw IllegalArgumentException("init needs two bytes at least")
        }
        sessionPresent = (variableHeader[0] & 0x01) == 0x01
        returnCode = Int64(variableHeader[1])
    }

    public func getReturnCode(): Int64 {
        return returnCode
    }

    protected func getVariableHeader(): Array<UInt8> {
        // Not needed, as the client never encodes a CONNACK
        return EMPTY_BYTE_ARRAY
    }

    public func isMessageIdRequired(): Bool {
        return false
    }

    public func getKey(): String {
        return KEY
    }

    public func toString(): String {
        return super.toString() + " session present:" + sessionPresent.toString() + " return code: " +
            returnCode.toString()
    }

    public func getSessionPresent(): Bool {
        return sessionPresent
    }
}

/**
 * MqttPingResp
 */
public class MqttPingResp <: MqttAck {
    public static let KEY: String = "Ping"

    public init() {
        super(MqttWireMessage.MESSAGE_TYPE_PINGRESP)
    }

    protected func getVariableHeader(): Array<UInt8> {
        return EMPTY_BYTE_ARRAY
    }

    public func isMessageIdRequired(): Bool {
        return false
    }

    public func getKey(): String {
        return KEY
    }
}

/**
 * MqttPubAck
 */
public class MqttPubAck <: MqttAck {
    public init(data: Array<UInt8>) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBACK)
        msgId = read2Bytes(data)
    }

    public init(publish: MqttPublish) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBACK)
        this.msgId = publish.getMessageId()
    }

    public init(messageId: Int64) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBACK)
        this.msgId = messageId
    }

    protected func getVariableHeader(): Array<UInt8> {
        return encodeMessageId()
    }
}

/**
 * MqttPubComp
 */
public class MqttPubComp <: MqttAck {
    public init(data: Array<UInt8>) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBCOMP)
        msgId = read2Bytes(data)
    }

    public init(publish: MqttPublish) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBCOMP)
        this.msgId = publish.getMessageId()
    }

    public init(msgId: Int64) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBCOMP)
        this.msgId = msgId
    }

    protected func getVariableHeader(): Array<UInt8> {
        return encodeMessageId()
    }
}

/**
 * MqttPubRec
 */
public class MqttPubRec <: MqttAck {
    public init(data: Array<UInt8>) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBREC)
        msgId = read2Bytes(data)
    }

    public init(publish: MqttPublish) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBREC)
        this.msgId = publish.getMessageId()
    }

    protected func getVariableHeader(): Array<UInt8> {
        return encodeMessageId()
    }
}

/**
 * MqttSuback
 */
public class MqttSuback <: MqttAck {
    private var grantedQos: Array<Int64> = []

    public init(data: Array<UInt8>) {
        super(MqttWireMessage.MESSAGE_TYPE_SUBACK)
        msgId = read2Bytes(data)
        if (data.size > 2) {
            grantedQos = UInt8ToInt64(data[2..data.size])
        }
    }

    protected func getVariableHeader(): Array<UInt8> {
        return EMPTY_BYTE_ARRAY
    }

    public func toString(): String {
        let sb: StringBuilder = StringBuilder()
        sb.append(super.toString())
        sb.append(" granted Qos")
        for (grantedQo in grantedQos) {
            sb.append(" ")
            sb.append(grantedQo)
        }
        return sb.toString()
    }

    public func getGrantedQos(): Array<Int64> {
        return grantedQos
    }
}

/**
 * MqttUnsubAck
 */
public class MqttUnsubAck <: MqttAck {
    public init(data: Array<UInt8>) {
        super(MqttWireMessage.MESSAGE_TYPE_UNSUBACK)
        msgId = read2Bytes(data)

    }

    protected func getVariableHeader(): Array<UInt8> {
        return EMPTY_BYTE_ARRAY
    }
}

func read2Bytes(data: Array<UInt8>): Int64 {
    try {
        return Int64.parse("0x" + toHexString(data[..2]))
    } catch (e: IllegalArgumentException | IndexOutOfBoundsException) {
        throw MqttException(e)
    }
}