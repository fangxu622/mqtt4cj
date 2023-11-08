/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */

package mqttv3

/**
 * countingInputStream
 */
public abstract class MqttWireMessage <: ToString {
    public static let MESSAGE_TYPE_CONNECT: UInt8 = 1

    public static let MESSAGE_TYPE_CONNACK: UInt8 = 2

    public static let MESSAGE_TYPE_PUBLISH: UInt8 = 3

    public static let MESSAGE_TYPE_PUBACK: UInt8 = 4

    public static let MESSAGE_TYPE_PUBREC: UInt8 = 5

    public static let MESSAGE_TYPE_PUBREL: UInt8 = 6

    public static let MESSAGE_TYPE_PUBCOMP: UInt8 = 7

    public static let MESSAGE_TYPE_SUBSCRIBE: UInt8 = 8

    public static let MESSAGE_TYPE_SUBACK: UInt8 = 9

    public static let MESSAGE_TYPE_UNSUBSCRIBE: UInt8 = 10

    public static let MESSAGE_TYPE_UNSUBACK: UInt8 = 11

    public static let MESSAGE_TYPE_PINGREQ: UInt8 = 12

    public static let MESSAGE_TYPE_PINGRESP: UInt8 = 13

    public static let MESSAGE_TYPE_DISCONNECT: UInt8 = 14

    protected static let STRING_ENCODING: String = "utf-8"

    public static let PACKET_NAMES = Array<String>(
        [
            "reserved",
            "CONNECT",
            "CONNACK",
            "PUBLISH",
            "PUBACK",
            "PUBREC",
            "PUBREL",
            "PUBCOMP",
            "SUBSCRIBE",
            "SUBACK",
            "UNSUBSCRIBE",
            "UNSUBACK",
            "PINGREQ",
            "PINGRESP",
            "DISCONNECT"
        ]
    )

    public static let FOUR_BYTE_INT_MAX: Int64 = 4294967295

    public static let VARIABLE_BYTE_INT_MAX: Int64 = 268435455

    private let typeT: UInt8

    protected var msgId: Int64

    protected var duplicate: Bool = false

    // private let token: MqttToken
    public init(typeT: UInt8) {
        this.typeT = typeT
        this.msgId = 0
    }

    protected func getMessageInfo(): UInt8

    public open func getPayload(): Array<UInt8> {
        return [0u8]
    }

    public func getType(): UInt8 {
        return typeT
    }

    public func getMessageId(): Int64 {
        return msgId
    }

    public func setMessageId(msgId: Int64): Unit {
        this.msgId = msgId
    }

    public open func getKey(): String {
        return getMessageId().toString()
    }

    public func getHeader(): Array<UInt8> {
        try {
            let first: Int64 = Int64(((getType() & 0x0f) << 4) ^ (getMessageInfo() & 0x0f))
            let varHeader: Array<UInt8> = getVariableHeader()
            let remLen: Int64 = varHeader.size + getPayload().size

            var fArray: ArrayList<UInt8> = ArrayList<UInt8>()
            fArray.append(UInt8(first))
            fArray.appendAll(encodeMBI(remLen))
            fArray.appendAll(varHeader)

            return fArray.toArray()
        } catch (ioe: IllegalArgumentException) {
            throw MqttException(ioe)
        }
    }

    protected func getVariableHeader(): Array<UInt8>

    public open func isMessageIdRequired(): Bool {
        return true
    }

    public static func createWireMessage(data: MqttPersistable): MqttWireMessage {
        var payload: Array<UInt8> = data.getPayloadBytes()
        // if (payload.isNone()) { // todo
        //     payload = [0u8]
        // }
        var mbais: MultiByteArrayInputStream = MultiByteArrayInputStream(
            data.getHeaderBytes(),
            data.getHeaderOffset(),
            data.getHeaderLength(),
            payload,
            data.getPayloadOffset(),
            data.getPayloadLength()
        )
        return createWireMessage(mbais)
    }

    private static func createWireMessage(bytes: Array<UInt8>): MqttWireMessage {
        let bais: ByteArrayStream = ByteArrayStream(bytes.size)
        bais.write(bytes)
        return createWireMessage(bais)

    }

    private static func createWireMessage(inputStream: InputStream): MqttWireMessage {
        try {
            let counter: CountingInputStream = CountingInputStream(inputStream)
            let first: Int64 = counter.read()

            let typeT: UInt8 = UInt8(first >> 4)
			let info: UInt8 =  UInt8(first) & 0x0f
			let remLen: Int64 = readMBI(counter).getValue()
			let totalToRead: Int64 = counter.getCounter() + remLen

            let result: MqttWireMessage
            let remainder: Int64 = totalToRead - counter.getCounter()
            var data: Array<UInt8> = Array<UInt8>(1, item: 0)

            if (remainder > 0) {
				data = Array<UInt8>(remainder, item: 0)
				counter.read(data)
			}

            if (typeT == MqttWireMessage.MESSAGE_TYPE_CONNECT) {
				result = MqttConnect(data)
			} else if (typeT == MqttWireMessage.MESSAGE_TYPE_PUBLISH) {
				result = MqttPublish(data)
			} else if (typeT == MqttWireMessage.MESSAGE_TYPE_PUBACK) {
				result = MqttPubAck(data)
			} else if (typeT == MqttWireMessage.MESSAGE_TYPE_PUBCOMP) {
				result = MqttPubComp(data)
			} else if (typeT == MqttWireMessage.MESSAGE_TYPE_CONNACK) {
				result = MqttConnack(data)
			} else if (typeT == MqttWireMessage.MESSAGE_TYPE_PINGREQ) {
				result = MqttPingReq()
			} else if (typeT == MqttWireMessage.MESSAGE_TYPE_PINGRESP) {
				result = MqttPingResp()
			} else if (typeT == MqttWireMessage.MESSAGE_TYPE_SUBSCRIBE) {
				result = MqttSubscribe(data)
			} else if (typeT == MqttWireMessage.MESSAGE_TYPE_SUBACK) {
				result = MqttSuback(data)
			} else if (typeT == MqttWireMessage.MESSAGE_TYPE_UNSUBSCRIBE) {
				result = MqttUnsubscribe(data)
			} else if (typeT == MqttWireMessage.MESSAGE_TYPE_UNSUBACK) {
				result = MqttUnsubAck(data)
			} else if (typeT == MqttWireMessage.MESSAGE_TYPE_PUBREL) {
				result = MqttPubRel(data)
			} else if (typeT == MqttWireMessage.MESSAGE_TYPE_PUBREC) {
				result = MqttPubRec(data)
			} else if (typeT == MqttWireMessage.MESSAGE_TYPE_DISCONNECT) {
				result = MqttDisconnect()
			} else {
				throw MqttException(MqttException.REASON_CODE_UNEXPECTED_ERROR)
			}
            return result
        } catch (io: IllegalArgumentException) {
			throw MqttException(io)
		}

    }

    public static func encodeMBI(number: Int64): Array<UInt8> {
        // validateVariableByteInt((int) number)
        var numBytes: Int64 = 0
        var no: Int64 = number
        var fArray: ArrayList<UInt8> = ArrayList<UInt8>()
        do {
            var digit: UInt8 = UInt8(no % 128)
            no = no / 128
            if (no > 0) {
                digit |= 0x80
            }
            fArray.append(digit)
            numBytes++
        } while ((no > 0) && (numBytes < 4))

        return fArray.toArray()
    }

    public static func readMBI(inputStream: InputStream): MultiByteInteger {
        var digit: UInt8
        var msgLength: Int64 = 0
        var multiplier: Int64 = 1
        var count: Int64 = 0

        do {
            digit = readFirstByte(inputStream, [0u8])
            count++
            msgLength += (Int64((digit & 0x7F)) * multiplier)
            multiplier *= 128
        } while ((digit & 0x80) != 0)

        if (msgLength < 0 || msgLength > VARIABLE_BYTE_INT_MAX) {
            throw SocketTimeoutException(
                "This property must be a number between 0 and " + VARIABLE_BYTE_INT_MAX.toString() + ". Read value was: " +
                    msgLength.toString()
            )
        }

        return MultiByteInteger(msgLength, count)
    }

    protected func encodeMessageId(): Array<UInt8> {
        return [0u8] // todo
    }

    public open func isRetryable(): Bool {
        return false
    }

    public func setDuplicate(duplicate: Bool): Unit {
        this.duplicate = duplicate
    }

    public static func encodeUTF8(stringToEncode: String): Array<UInt8> {
        try {
            let encodedString = stringToEncode.toArray()
            let byte1 = UInt8((encodedString.size.unsignedRightShift(8))) & 0xFF
            let byte2 = UInt8((encodedString.size.unsignedRightShift(0))) & 0xFF

            var eArray = Array<UInt8>(encodedString.size + 2, item: 0)
            eArray.set(0, byte1)
            eArray.set(1, byte2)
            encodedString.copyTo(eArray, 0, 2, encodedString.size)
            return eArray
        } catch (ex: IndexOutOfBoundsException) {
            throw MqttException(ex)
        }
    }

    public static func decodeUTF8(input: InputStream): String {
        return "" // todo
    }

    private static func validateUTF8String(input: String): Unit {
    }

    public static func validateVariableByteInt(value: Int64): Unit {
        // if (value < 0 || value > VARIABLE_BYTE_INT_MAX) {
        // 	throw new IllegalArgumentException("This property must be a number between 0 and " + VARIABLE_BYTE_INT_MAX);
        // }

    }

    // public func getToken(): MqttToken {
    // 	return token
    // }

    // public func setToken(token: MqttToken): Unit {
    // 	this.token = token
    // }

    public open func toString(): String {
        return PACKET_NAMES[Int64(typeT)]
    }
}

/**
 * MqttDisconnect
 */
public class MqttDisconnect <: MqttWireMessage {
    public static let KEY: String = "Disc"

    public init() {
        super(MqttWireMessage.MESSAGE_TYPE_DISCONNECT)
    }

    protected func getMessageInfo(): UInt8 {
        return 0
    }

    protected func getVariableHeader(): Array<UInt8> {
        return [0u8]
    }

    public func isMessageIdRequired(): Bool {
        return false
    }

    public func getKey(): String {
        return KEY
    }
}

/**
 * MqttPingReq
 */
public class MqttPingReq <: MqttWireMessage {
    public static let KEY: String = "Ping"

    public init() {
        super(MqttWireMessage.MESSAGE_TYPE_PINGREQ)
    }

    public func isMessageIdRequired(): Bool {
        return false
    }

    protected func getVariableHeader(): Array<UInt8> {
        return [0u8]
    }

    protected func getMessageInfo(): UInt8 {
        return 0
    }

    public func getKey(): String {
        return KEY
    }
}
