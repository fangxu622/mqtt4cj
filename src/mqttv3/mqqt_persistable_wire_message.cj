/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

/**
 * MqttPersistableWireMessage
 */
public abstract class MqttPersistableWireMessage <: MqttWireMessage & MqttPersistable {
    public init(typeT: UInt8) {
        super(typeT)
    }

    public func getHeaderBytes(): Array<UInt8> {
        try {
            return getHeader()
        } catch (ex: MqttException) {
            throw MqttPersistenceException(ex.getCause().getOrThrow())
        }
    }

    public func getHeaderLength(): Int64 {
        getHeaderBytes().size
    }

    public func getHeaderOffset(): Int64 {
        return 0
    }

    public func getPayloadBytes(): Array<UInt8> {
        try {
            return getPayload()
        } catch (ex: MqttException) {
            throw MqttPersistenceException(ex.getCause().getOrThrow())
        }
    }

    public open func getPayloadLength(): Int64 {
        return 0
    }

    public func getPayloadOffset(): Int64 {
        return 0
    }
}

/**
 * MqttPublish
 */
public class MqttPublish <: MqttPersistableWireMessage {
    private let message: MqttMessage

    private let topicName: String

    private var encodedPayload = Option<Array<UInt8>>.None

    public init(name: String, message: MqttMessage) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBLISH)
        this.topicName = name
        this.message = message
    }

    public init(info: UInt8, data: Array<UInt8>) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBLISH)
        this.message = MqttReceivedMessage()
        this.message.setQos(Int64((info >> 1) & 0x03))
        if ((info & 0x01) == 0x01) {
            this.message.setRetained(true)
        }
        if ((info & 0x08) == 0x08) {
            this.message.setDuplicate(true)
        }

        let input = ArrayInputStream(data)
        this.topicName = decodeUTF8(input)
        if (this.message.getQos() > 0) {
            this.msgId = input.readUInt16()
        }
        let payload: Array<UInt8> = Array<UInt8>(input.remainLength, item: 0)
        input.readFully(payload)
        LOGGER.debug("MqttPublish", "init", "${input.remainLength} ${payload.size}")
        this.message.setPayload(payload)
    }

    public func toString(): String {
        // Convert the first few bytes of the payload into a hex string
        let hex = StringBuilder()
        let payload = message.getPayload()
        let limit = min(payload.size, 20)
        hex.append(toHexString(payload[..limit]))

        // It will not always be possible to convert the binary payload into characters
        // but never-the-less we attempt to do this as it is often useful
        let string = try {
            String.fromUtf8(payload[..limit])
        } catch (e: Exception) {
            "?"
        }

        let sb = StringBuilder()
        sb.append(super.toString())
        sb.append(" qos:${message.getQos()}")
        if (message.getQos() > 0) {
            sb.append(" msgId:${msgId}")
        }
        sb.append(" retained:${message.isRetained()}")
        sb.append(" dup:${duplicate}")
        sb.append(" topic:\"${topicName}\"")
        sb.append(" payload:[hex:${hex}")
        sb.append(" utf8:\"${string}\"")
        sb.append(" length:${payload.size}]")

        return sb.toString()
    }

    protected func getMessageInfo(): UInt8 {
        var info: UInt8 = UInt8(message.getQos() << 1 & 0xFF)
        if (message.isRetained()) {
            info |= 0x01
        }
        if (message.isDuplicate() || duplicate) {
            info |= 0x08
        }

        return info
    }

    public func getTopicName(): String {
        return topicName
    }

    public func getMessage(): MqttMessage {
        return message
    }

    protected static func encodePayload(message: MqttMessage): Array<UInt8> {
        return message.getPayload()
    }

    public func getPayload(): Array<UInt8> {
        if (encodedPayload.isNone()) {
            LOGGER.debug("MqttPublish", "getPayload", "${message.getPayload().size}")
            encodedPayload = encodePayload(message)
        }
        return encodedPayload.getOrThrow()
    }

    public func getPayloadLength(): Int64 {
        return getPayload().size
    }

    public override func setMessageId(msgId: Int64): Unit {
        super.setMessageId(msgId)
        (message as MqttReceivedMessage)?.setMessageId(msgId)
    }

    protected func getVariableHeader(): Array<UInt8> {
        try {
            let outStream: ByteArrayStream = ByteArrayStream()
            encodeUTF8(outStream, topicName)
            if (message.getQos() > 0) {
                outStream.write(toU16Bytes(msgId))
            }
            let variableHeaders = outStream.bytes()
            return variableHeaders
        } catch (ioe: IllegalArgumentException) {
            throw MqttException(ioe)
        }
    }

    public func isMessageIdRequired(): Bool {
        return true
    }
}

public class MqttPubRel <: MqttPersistableWireMessage {
    public init(pubRec: MqttPubRec) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBREL)
        this.setMessageId(pubRec.getMessageId())
    }

    public init(data: Array<UInt8>) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBREL)
        let input = ArrayInputStream(data)
        this.msgId = input.readUInt16()
    }

    protected func getVariableHeader(): Array<UInt8> {
        return encodeMessageId()
    }

    protected func getMessageInfo(): UInt8 {
        return if (duplicate) {
            8
        } else {
            0
        } | 2
    }

    public func toString(): String {
        return "${super.toString()} msgId ${msgId}"
    }
}
