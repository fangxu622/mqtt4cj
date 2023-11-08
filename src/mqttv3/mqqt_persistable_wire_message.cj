package mqttv3

/**
 * MqttPersistableWireMessage
 */
public abstract class MqttPersistableWireMessage <: MqttWireMessage & MqttPersistable {
    public static let KEY: String = "Disc"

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

    public func getPayloadLength(): Int64 {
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

    private static var encodedPayload = Option<Array<UInt8>>.None

    public init(name: String, message: MqttMessage) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBLISH)
        topicName = name
        this.message = message
    }

    public init(data: Array<UInt8>) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBLISH)
        message = MqttMessage()
        topicName = ""
    }
    protected func getMessageInfo(): UInt8 {
        return 0
    }

    protected func getVariableHeader(): Array<UInt8> {
        return [0u8]
    }

    public func getTopicName(): String {
		return topicName
	}

    public func getMessage(): MqttMessage {
		return message
	}

//     public func getPayload(): Array<UInt8>{}

//     public func getPayloadLength(): Int64 {}

//     public func setMessageId(msgId: Int64): Unit {}

//     public func isMessageIdRequired(): Bool {}
// }
}
public class MqttPubRel <: MqttPersistableWireMessage {
    public init(data: Array<UInt8>) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBREL)
    }

    public init(pubRec: MqttPubRec) {
        super(MqttWireMessage.MESSAGE_TYPE_PUBREL)

    }

    protected func getVariableHeader(): Array<UInt8> {
        return encodeMessageId()
    }

    protected func getMessageInfo(): UInt8 {
        return 0
    }
}