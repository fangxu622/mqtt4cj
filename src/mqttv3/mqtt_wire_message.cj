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

    var token: ?MqttToken = None

    /*
     * init
     * @param typeT - UInt8
     */
    public init(typeT: UInt8) {
        this.typeT = typeT
        this.msgId = 0
    }

    protected func getMessageInfo(): UInt8

    /**
     * supply the payload bytes.
     * 
     * @return The payload byte array
     * @throws MqttException
     *             if an exception occurs whilst getting the payload
     */
    public open func getPayload(): Array<UInt8> {
        return EMPTY_BYTE_ARRAY
    }

    /**
     * @return the type of the message.
     */
    public func getType(): UInt8 {
        return typeT
    }

    /**
     * @return the MQTT message ID.
     */
    public func getMessageId(): Int64 {
        return msgId
    }

    /**
     * Sets the MQTT message ID.
     * 
     * @param msgId
     *            the MQTT message ID
     */
    public open func setMessageId(msgId: Int64): Unit {
        this.msgId = msgId
    }

    /**
     * Returns a key associated with the message. For most message types this will
     * be unique. For connect, disconnect and ping only one message of this type is
     * allowed so a fixed key will be returned
     * 
     * @return key a key associated with the message
     */
    public open func getKey(): String {
        return getMessageId().toString()
    }

    /**
     * getHeader
     * 
     * @return Array<UInt8>
     */
    public func getHeader(): Array<UInt8> {
        try {
            let first: UInt8 = ((getType() & 0x0f) << 4) ^ (getMessageInfo() & 0x0f)
            let varHeader: Array<UInt8> = getVariableHeader()
            let remLen: Int64 = varHeader.size + getPayload().size

            var fArray: ArrayList<UInt8> = ArrayList<UInt8>()
            fArray.append(first)
            fArray.appendAll(encodeMBI(remLen))
            fArray.appendAll(varHeader)

            return fArray.toArray()
        } catch (ioe: IllegalArgumentException) {
            throw MqttException(ioe)
        }
    }

    protected func getVariableHeader(): Array<UInt8>

    /**
     * @return whether or not this message needs to include a message ID.
     */
    public open func isMessageIdRequired(): Bool {
        return true
    }

    /**
     * createWireMessage
     *
     * @param data = MqttPersistable
     * @return MqttWireMessage
     */
    public static func createWireMessage(data: MqttPersistable): MqttWireMessage {
        let payload: Array<UInt8> = data.getPayloadBytes()
        let mbais = ArrayInputStream(
            data.getHeaderBytes()[data.getHeaderOffset()..data.getHeaderLength()],
            payload[data.getPayloadOffset()..data.getPayloadLength()]
        )
        return createWireMessage(mbais)
    }

    /**
     * createWireMessage
     *
     * @param bytes = Array<UInt8>
     * @return MqttWireMessage
     */
    public static func createWireMessage(bytes: Array<UInt8>): MqttWireMessage {
        let bais: ByteArrayStream = ByteArrayStream(bytes.size)
        bais.write(bytes)
        return createWireMessage(bais)
    }

    private static func createWireMessage(inputStream: InputStream): MqttWireMessage {
        try {
            let counter: CountingInputStream = CountingInputStream(inputStream)
            let first: UInt8 = readOneByte(counter, [0u8])
            let typeT: UInt8 = first >> 4
            let info: UInt8 = first & 0x0f
            let remLen: Int64 = readMBI(counter).getValue()
            let totalToRead: Int64 = counter.getCounter() + remLen

            let result: MqttWireMessage
            let remainder: Int64 = totalToRead - counter.getCounter()
            var data: Array<UInt8> = EMPTY_BYTE_ARRAY

            if (remainder > 0) {
                data = Array<UInt8>(remainder, item: 0)
                counter.read(data)
            }

            if (typeT == MqttWireMessage.MESSAGE_TYPE_CONNECT) {
                result = MqttConnect(data)
            } else if (typeT == MqttWireMessage.MESSAGE_TYPE_PUBLISH) {
                result = MqttPublish(info, data)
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
        } catch (io: IllegalArgumentException | IllegalStateException) {
            throw MqttException(io)
        }
    }

    /**
     * encodeMBI
     *
     * @param number = Int64
     * @return Array<UInt8>
     */
    public static func encodeMBI(number: Int64): Array<UInt8> {
        validateVariableByteInt(number)
        var numBytes: Int64 = 0
        var no: Int64 = number
        var fArray: ArrayList<UInt8> = ArrayList<UInt8>()
        do {
            var digit: UInt8 = UInt8(no % 128 & 0xFF)
            no = no / 128
            if (no > 0) {
                digit |= 0x80
            }
            fArray.append(digit)
            numBytes++
        } while ((no > 0) && (numBytes < 4))

        return fArray.toArray()
    }

    /**
     * Decodes an MQTT Multi-Byte Integer from the given stream.
     * 
     * @param in
     *            the input stream
     * @return {@link MultiByteInteger}
     * @throws IOException
     *             if an exception occurs when reading the input stream
     */
    public static func readMBI(inputStream: InputStream): MultiByteInteger {
        var digit: UInt8
        var msgLength: Int64 = 0
        var multiplier: Int64 = 1
        var count: Int64 = 0

        let buf = [0u8]
        do {
            digit = readOneByte(inputStream, buf)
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

    /*
     * encodeMessageId
     * @return Array<UInt8>
     */
    protected func encodeMessageId(): Array<UInt8> {
        return toU16Bytes(msgId)
    }

    /*
     * setDuplicate
     * @param duplicate - Bool
     */
    public func setDuplicate(duplicate: Bool): Unit {
        this.duplicate = duplicate
    }

    /**
     * Encodes a String given into UTF-8, before writing this to the
     * DataOutputStream the length of the encoded string is encoded into two bytes
     * and then written to the
     * DataOutputStream. @link{DataOutputStream#writeUFT(String)} should be no
     * longer used. @link{DataOutputStream#writeUFT(String)} does not correctly
     * encode UTF-16 surrogate characters.
     * 
     * @param dos
     *            The stream to write the encoded UTF-8 String to.
     * @param stringToEncode
     *            The String to be encoded
     * @throws MqttException
     *             Thrown when an error occurs with either the encoding or writing
     *             the data to the stream
     */
    public static func encodeUTF8(outStream: ByteArrayStream, stringToEncode: String) {
        validateUTF8String(stringToEncode)
        try {
            let encodedString = stringToEncode.toArray()
            let byte1 = UInt8((encodedString.size >> 8) & 0xFF)
            let byte2 = UInt8(encodedString.size & 0xFF)
            outStream.write(byte1, byte2)
            outStream.write(encodedString)
        } catch (ex: Exception) {
            throw MqttException(ex)
        }
    }

    /**
     * Decodes a UTF-8 string from the DataInputStream
     * provided. @link(DataInoutStream#readUTF()) should be no longer used,
     * because @link(DataInoutStream#readUTF()) does not decode UTF-16 surrogate
     * characters correctly.
     * 
     * @param input
     *            The input stream from which to read the encoded string
     * @return a decoded String from the DataInputStream
     * @throws MqttException
     *             thrown when an error occurs with either reading from the stream
     *             or decoding the encoded string.
     */
    public static func decodeUTF8(input: ByteArrayStream): String {
        let encodedLength: Int64
        try {
            encodedLength = readUInt16(input)

            var encodedString: Array<UInt8> = Array<UInt8>(encodedLength, item: 0)
            input.read(encodedString)
            let output: String = String.fromUtf8(encodedString)
            validateUTF8String(output)
            return output
        } catch (ex: IllegalArgumentException) {
            throw MqttException(ex)
        }
    }

    static func decodeUTF8(input: ArrayInputStream): String {
        try {
            let encodedLength = input.readUInt16()
            let encodedString: Array<UInt8> = Array<UInt8>(encodedLength, item: 0)
            input.read(encodedString)
            // LOGGER.debug("","decodeUTF8","${encodedLength} ${encodedString}")
            let output: String = String.fromUtf8(encodedString)
            validateUTF8String(output)
            return output
        } catch (ex: Exception) {
            // LOGGER.debug("","decodeUTF8","",None,ex)
            throw MqttException(ex)
        }
    }

    static func validateUTF8String(input: String): Unit {
        var arr: Array<Char> = input.toRuneArray()
        var i: Int64 = 0
        while (i < arr.size) {
            var isBad: Bool = false
            var c: Char = arr[i]
            // Check for mismatched surrogates
            if (c >= '\u{D800}' && c < '\u{D900}') { // c >= MIN_HIGH_SURROGATE && c < (MAX_HIGH_SURROGATE + 1);
                i++
                if (i == arr.size) {
                    isBad = true /* Trailing high surrogate */
                } else {
                    var c2: Char = arr[i]
                    if (c2 >= '\u{DC00}' && c2 < '\u{E000}') { // c >= MIN_LOW_SURROGATE && c < (MAX_LOW_SURROGATE + 1)
                        var ch: UInt32 = (((UInt32(c) & 0x3ff) << 10)) | (UInt32(c2) & 0x3ff)
                        if ((ch & 0xffff) == 0xffff || (ch & 0xffff) == 0xfffe) {
                            isBad = true /* Noncharacter in base plane */
                        }
                    } else {
                        isBad = true /* No low surrogate */
                    }
                }
            } else if (UInt32(c) <= 0x9F && (UInt32(c) >= 0x7F || (UInt32(c) >> 5 == 0)) || c >= '\u{DC00}' && c <
                '\u{E000}' || UInt32(c) >= 0xfdd0 && (UInt32(c) <= 0xfddf || UInt32(c) >= 0xfffe)) {
                isBad = true
            } // Control character : codePoint <= 0x9F && (codePoint >= 0x7F || (codePoint >>> 5 == 0))|| non-character in other nonbase plane 
            if (isBad) {
                throw IllegalArgumentException("Invalid UTF-8 char: ${c}")
            }
            i++
        }
    }

    /*
     * validateVariableByteInt
     * @param value = Int64
     */
    public static func validateVariableByteInt(value: Int64): Unit {
        if (value < 0 || value > VARIABLE_BYTE_INT_MAX) {
            throw IllegalArgumentException("This property must be a number between 0 and ${VARIABLE_BYTE_INT_MAX}")
        }
    }

    /**
     * Get the token associated with the message.
     *
     * @return The token associated with the message.
     */
    public func getToken(): ?MqttToken {
        return token
    }

    /**
     * Set the token associated with the message.
     *
     * @param token the token associated with the message.
     */
    public func setToken(token: MqttToken): Unit {
        this.token = token
    }

    /*
     * toString
     * @return String
     */
    public open func toString(): String {
        return PACKET_NAMES[Int64(typeT)]
    }
}

/**
 * MqttDisconnect
 */
public class MqttDisconnect <: MqttWireMessage {
    public static let KEY: String = "Disc"

    /**
     * init
     */
    public init() {
        super(MqttWireMessage.MESSAGE_TYPE_DISCONNECT)
    }

    protected func getMessageInfo(): UInt8 {
        return 0u8
    }

    protected func getVariableHeader(): Array<UInt8> {
        return EMPTY_BYTE_ARRAY
    }

    /**
     * Returns whether or not this message needs to include a message ID.
     */
    public func isMessageIdRequired(): Bool {
        return false
    }

    /**
     * getKey
     * @return String
     */
    public func getKey(): String {
        return KEY
    }
}

/**
 * MqttPingReq
 */
public class MqttPingReq <: MqttWireMessage {
    public static let KEY: String = "Ping"

    /**
     * init
     */
    public init() {
        super(MqttWireMessage.MESSAGE_TYPE_PINGREQ)
    }

    /**
     * Returns whether or not this message needs to include a message ID.
     */
    public func isMessageIdRequired(): Bool {
        return false
    }

    /**
     * getVariableHeader
     * @return Array<UInt8>
     */
    protected func getVariableHeader(): Array<UInt8> {
        return EMPTY_BYTE_ARRAY
    }

    protected func getMessageInfo(): UInt8 {
        return 0u8
    }

    /**
     * getKey
     * @return String
     */
    public func getKey(): String {
        return KEY
    }
}

public class MqttConnect <: MqttWireMessage {
    public static let KEY: String = "Con"

    private var clientId: String

    private var cleanSession: Bool = false

    private var willMessage = Option<MqttMessage>.None

    private var userName = Option<String>.None

    private var userpass = Option<Array<Rune>>.None

    private var keepAliveInterval: Int64

    private var willDestination: ?String = None

    private var mqttVersion: Int64 = 0

    /**
     * Constructor for an on the wire MQTT connect message
     *
     * @param data
     *            the data byte array
     * @throws IOException
     *             thrown if an exception occurs when reading the input streams
     * @throws MqttException
     *             thrown if an exception occurs when decoding UTF-8
     */
    public init(data: Array<UInt8>) {
        super(MqttWireMessage.MESSAGE_TYPE_CONNECT)
        let input = ArrayInputStream(data)
        decodeUTF8(input)
        input.readByte()
        input.readByte()
        keepAliveInterval = input.readUInt16()
        clientId = decodeUTF8(input)
    }

    /*
     * init
     * @param clientId - String
     * @param mqttVersion - Int64
     * @param cleanSession - Bool
     * @param keepAlive - Duration
     * @param userName - ?String
     * @param password - ?Array<Rune>
     * @param willMessage - ?MqttMessage
     * @param willDestination - ?String
     */
    public init(
        clientId: String,
        mqttVersion: Int64,
        cleanSession: Bool,
        keepAlive: Duration,
        userName: ?String,
        password: ?Array<Rune>,
        willMessage: ?MqttMessage,
        willDestination: ?String
    ) {
        super(MqttWireMessage.MESSAGE_TYPE_CONNECT)
        this.clientId = clientId
        this.cleanSession = cleanSession
        this.keepAliveInterval = keepAlive.toSeconds()
        this.userName = userName

        if (password.isSome()) {
            this.userpass = password.getOrThrow().clone()
        }

        this.willMessage = willMessage
        this.willDestination = willDestination
        if (mqttVersion != MqttConnectOptions.MQTT_VERSION_DEFAULT && mqttVersion != MqttConnectOptions.MQTT_VERSION_3_1 &&
            mqttVersion != MqttConnectOptions.MQTT_VERSION_3_1_1) {
            throw IllegalArgumentException(
                "An incorrect version was used \"${mqttVersion}\". Acceptable version options are ${MqttConnectOptions.MQTT_VERSION_DEFAULT}, ${MqttConnectOptions.MQTT_VERSION_3_1} and ${MqttConnectOptions.MQTT_VERSION_3_1_1}."
            )
        }
        this.mqttVersion = mqttVersion
    }

    /*
     * toString
     * @return String
     */
    public func toString(): String {
        let rc: String = super.toString()
        return rc + " clientId " + clientId + " keepAliveInterval " + keepAliveInterval.toString()
    }

    protected func getMessageInfo(): UInt8 {
        return 0u8
    }

    /*
     * isCleanSession
     * @return Bool
     */
    public func isCleanSession(): Bool {
        return cleanSession
    }

    protected func getVariableHeader(): Array<UInt8> {
        try {
            let outStream: ByteArrayStream = ByteArrayStream()
            if (mqttVersion == 3) {
                encodeUTF8(outStream, "MQIsdp")
            } else if (mqttVersion == 4) {
                encodeUTF8(outStream, "MQTT")
            }
            outStream.write(UInt8(mqttVersion & 0xFF))

            var connectFlags: Byte = 0
            if (cleanSession) {
                connectFlags |= 0x02
            }

            if (willMessage.isSome()) {
                connectFlags |= 0x04
                connectFlags = connectFlags | UInt8((willMessage.getOrThrow().getQos() << 3 & 0xFF))
                if (willMessage.getOrThrow().isRetained()) {
                    connectFlags |= 0x20
                }
            }

            if (userName.isSome()) {
                connectFlags |= 0x80
                if (userpass.isSome()) {
                    connectFlags |= 0x40
                }
            }

            outStream.write(connectFlags)
            outStream.write(toU16Bytes(keepAliveInterval))
            let variableHeaders = outStream.bytes()
            return variableHeaders
        } catch (ioe: IllegalArgumentException) {
            throw MqttException(ioe)
        }
    }

    /**
     * supply the payload bytes.
     * 
     * @return The payload byte array
     * @throws MqttException
     *             if an exception occurs whilst getting the payload
     */
    public func getPayload(): Array<UInt8> {
        try {
            let outStream: ByteArrayStream = ByteArrayStream()
            encodeUTF8(outStream, clientId)

            if (willMessage.isSome()) {
                encodeUTF8(outStream, willDestination())

                var eArray3 = toU16Bytes(willMessage.getOrThrow().getPayload().size)
                outStream.write(eArray3)
                outStream.write(willMessage.getOrThrow().getPayload())
            }

            if (userName.isSome()) {
                encodeUTF8(outStream, userName.getOrThrow())
                if (userpass.isSome()) {
                    encodeUTF8(outStream, String(userpass.getOrThrow()))
                }
            }
            let payload = outStream.bytes()
            return payload
        } catch (ex: IllegalArgumentException) {
            throw MqttException(ex)
        }
    }

    /**
     * Returns whether or not this message needs to include a message ID.
     */
    public func isMessageIdRequired(): Bool {
        return false
    }

    /**
     * getKey
     * @return String
     */
    public func getKey(): String {
        return KEY
    }
}

public class MqttUnsubscribe <: MqttWireMessage {
    private var count: Int64
    private let names: Array<String>

    /**
     * Constructs an MqttUnsubscribe
     * 
     * @param names
     *            The topics to unsubscribe from
     */
    public init(names: Array<String>) {
        super(MqttWireMessage.MESSAGE_TYPE_UNSUBSCRIBE)
        this.names = names.clone()
        this.count = names.size
    }

    /**
     * Constructs an MqttUnsubscribe
     * 
     * @param data
     *            Array<UInt8>
     */
    public init(data: Array<UInt8>) {
        super(MqttWireMessage.MESSAGE_TYPE_UNSUBSCRIBE)
        let input: ByteArrayStream = ByteArrayStream()
        input.write(data)
        msgId = readUInt16(input)
        count = 0
        names = Array<String>(10, item: "")
        var end = false
        while (!end) {
            try {
                names[count] = decodeUTF8(input)
                count++
            } catch (e: Exception) {
                end = true
            }
        }
        LOGGER.debug("MqttUnsubscribe", "init", "${msgId} ${count} ${names}")
    }

    /*
     * toString
     * @return String
     */
    public func toString(): String {
        let sb: StringBuilder = StringBuilder()
        sb.append(super.toString())
        sb.append(" names:[")
        for (i in 0..count) {
            if (i > 0) {
                sb.append(", ")
            }
            sb.append("\"" + names[i] + "\"")
        }
        sb.append("]")
        return sb.toString()
    }

    protected func getMessageInfo(): UInt8 {
        if (duplicate) {
            8
        } else {
            0
        } | 2
    }

    protected func getVariableHeader(): Array<UInt8> {
        try {
            let outStream: ByteArrayStream = ByteArrayStream()
            outStream.write(toU16Bytes(msgId))
            let variableHeaders = outStream.bytes()
            return variableHeaders
        } catch (ioe: IllegalArgumentException) {
            throw MqttException(ioe)
        }
    }

    /**
     * supply the payload bytes.
     * 
     * @return The payload byte array
     * @throws MqttException
     *             if an exception occurs whilst getting the payload
     */
    public func getPayload(): Array<UInt8> {
        try {
            let outStream: ByteArrayStream = ByteArrayStream()
            for (name in names[..count]) {
                encodeUTF8(outStream, name)
            }
            let payload = outStream.bytes()
            return payload
        } catch (ioe: IllegalArgumentException) {
            throw MqttException(ioe)
        }
    }
}

public class MqttSubscribe <: MqttWireMessage {
    private var names: Array<String>
    private var qos: Array<Int64>
    private var count: Int64

    /**
     * Constructor for an on the wire MQTT subscribe message
     *
     * @param data
     *            the data byte array
     * @throws IOException
     *             if an exception occurs whilst reading the input stream
     */
    public init(data: Array<UInt8>) {
        super(MqttWireMessage.MESSAGE_TYPE_SUBSCRIBE)
        let input: ArrayInputStream = ArrayInputStream(data)
        msgId = input.readUInt16()
        count = 0
        names = Array<String>(10, item: "")
        qos = Array<Int64>(10, item: 0)
        var end = false
        while (!end) {
            try {
                names[count] = decodeUTF8(input)
                qos[count] = Int64(input.readByte())
                count++
            } catch (e: Exception) {
                // LOGGER.debug("MqttSubscribe", "init", "${count} ${names} ${qos}",None,e)
                end = true
            }
        }
        LOGGER.debug("MqttSubscribe", "init", "${count} ${names} ${qos}")
    }

    /**
     * Constructor for an on the wire MQTT subscribe message
     * 
     * @param names
     *            - one or more topics to subscribe to
     * @param qos
     *            - the max QoS that each each topic will be subscribed at
     */
    public init(names: Array<String>, qos: Array<Int64>) {
        super(MqttWireMessage.MESSAGE_TYPE_SUBSCRIBE)
        if (names.size != qos.size) {
            throw IllegalArgumentException()
        }

        this.names = names.clone()
        this.qos = qos.clone()
        this.count = names.size

        for (qo in qos) {
            MqttMessage.validateQos(qo)
        }
    }

    /*
     * toString
     * @return String
     */
    public func toString(): String {
        let sb: StringBuilder = StringBuilder()
        sb.append(super.toString())
        sb.append(" names:[")
        for (i in 0..count) {
            if (i > 0) {
                sb.append(", ")
            }
            sb.append("\"${names[i]}\"")
        }
        sb.append("] qos:[")
        for (i in 0..count) {
            if (i > 0) {
                sb.append(", ")
            }
            sb.append(qos[i])
        }
        sb.append("]")
        return sb.toString()
    }

    protected func getMessageInfo(): UInt8 {
        if (duplicate) {
            8
        } else {
            0
        } | 2
    }

    protected func getVariableHeader(): Array<UInt8> {
        try {
            let outStream: ByteArrayStream = ByteArrayStream()
            outStream.write(toU16Bytes(msgId))
            let variableHeaders = outStream.bytes()
            return variableHeaders
        } catch (ioe: IllegalArgumentException) {
            throw MqttException(ioe)
        }
    }

    /**
     * supply the payload bytes.
     * 
     * @return The payload byte array
     * @throws MqttException
     *             if an exception occurs whilst getting the payload
     */
    public func getPayload(): Array<UInt8> {
        try {
            let outStream: ByteArrayStream = ByteArrayStream()
            for (i in 0..names.size) {
                encodeUTF8(outStream, names[i])
                outStream.write(UInt8(qos[i] & 0xFF))
            }
            let payload = outStream.bytes()
            return payload
        } catch (ioe: IllegalArgumentException) {
            throw MqttException(ioe)
        }
    }
}
