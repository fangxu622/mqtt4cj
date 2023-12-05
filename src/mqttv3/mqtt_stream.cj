/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

/**
 * countingInputStream
 */
public class CountingInputStream <: InputStream {
    private let input: InputStream

    private var counter: Int64

    public init(counterStream: InputStream) {
        this.input = counterStream
        this.counter = 0
    }

    public override func read(buffer: Array<UInt8>): Int64 {
        return input.read(buffer)
    }

    public func getCounter(): Int64 {
        return counter
    }

    public func resetCounter(): Unit {
        counter = 0
    }
}

/**
 * MqttInputStream
 */
public class MqttInputStream <: InputStream {
    private let CLASS_NAME: String = "MqttInputStream"
    private let log: Logger = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, CLASS_NAME)
    private let clientState: ?ClientState
    private var input: InputStream
    private var outByteArrayStream: ByteArrayStream
    private var remLen: Int64
    private var packetLen: Int64 = 0
    private var packet: Array<UInt8> = Array<UInt8>(1024, item: 0)

    public init(clientState: ?ClientState, input: InputStream) {
        this.clientState = clientState
        this.input = input
        this.outByteArrayStream = ByteArrayStream()
        this.remLen = -1
    }

    public override func read(buffer: Array<UInt8>): Int64 {
        input.read(buffer)
    }

    public func readMqttWireMessage(): ?MqttWireMessage {
        let methodName: String = "readMqttWireMessage"
        var message = Option<MqttWireMessage>.None
        try {
            // read header
            if (remLen < 0) {
                // Assume we can read the whole header at once.
                // The header is very small so it's likely we are able to read it fully or not at all.
                // This keeps the parser lean since we don't need to cope with a partial header.
                // Should we lose synch with the stream, the keepalive mechanism would kick in closing the connection.
                outByteArrayStream.clear()

                let first: Byte = readOneByte(input, [0u8])
                //clientState?.notifyReceivedBytes(1)
                var firstType: UInt8 = UInt8((first >> 4) & 0x0F)
                if ((firstType < MqttWireMessage.MESSAGE_TYPE_CONNECT) || (firstType > MqttWireMessage.
                    MESSAGE_TYPE_DISCONNECT)) {
                    // Invalid MQTT message type...
                    throw MqttException(MqttException.REASON_CODE_INVALID_MESSAGE)
                }
                remLen = MqttWireMessage.readMBI(input).getValue()
                outByteArrayStream.write(first)
                outByteArrayStream.write(MqttWireMessage.encodeMBI(remLen))

                packet = Array<UInt8>(outByteArrayStream.length + remLen, item: 0)
                packetLen = 0
            }

            // read remaining packet
            if (remLen >= 0) {
                // the remaining packet can be read with timeouts
                readFully()
                // reset packet parsing state 
                remLen = -1

                let header: Array<UInt8> = outByteArrayStream.bytes()
                header.copyTo(packet, 0, 0, header.size)
                message = MqttWireMessage.createWireMessage(packet)
                // @TRACE 301= received {0} 
                log.trace(CLASS_NAME, methodName, "301", [message])
                log.trace(CLASS_NAME, methodName, "got msg ${header}")
            }
        } catch (_: SocketException) {
            // ignore socket read timeout
        }
        return message
    }

    private func readFully(): Unit {
        var off: Int64 = outByteArrayStream.length + packetLen
        var len: Int64 = remLen - packetLen
        if (len < 0) {
            throw IllegalArgumentException()
        }
        var n: Int64 = 0
        while (n < len) {
            var count: Int64 = -1
            try {
                count = input.read(packet[off + n..off + len])
            } catch (e: Exception) {
                // remember the packet read so far 
                packetLen += n
                throw e
            }

            if (count < 0) {
                throw IllegalStateException("EOF")
            }
            //clientState?.notifyReceivedBytes(count)
            n += count
        }
    }
}

/**
 * MqttOutputStream
 */
public class MqttOutputStream <: OutputStream {
    private static let CLASS_NAME: String = "MqttOutputStream"
    private let log: Logger = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, CLASS_NAME)
    private var clientState: ?ClientState
    private var outStream: BufferedOutputStream<OutputStream>

    public init(clientState: ?ClientState, outStream: OutputStream) {
        this.clientState = clientState
        this.outStream = BufferedOutputStream(outStream)
    }

    public func flush(): Unit {
        outStream.flush()
    }

    public func write(b: Array<UInt8>): Unit {
        outStream.write(b)
        //clientState?.notifySentBytes(b.size)
    }

    public func write(message: MqttWireMessage): Unit {
        let methodName: String = "write"
        var bytes: Array<UInt8> = message.getHeader()
        var pl: Array<UInt8> = message.getPayload()
        outStream.write(bytes)
        //clientState?.notifySentBytes(bytes.size)

        var offset: Int64 = 0
        var chunckSize: Int64 = 1024
        while (offset < pl.size) {
            var length: Int64 = math.min(chunckSize, pl.size - offset)
            outStream.write(pl[offset..offset + length])
            offset += chunckSize
            //clientState?.notifySentBytes(length)
        }

        // @TRACE 529= sent {0}
        log.trace(CLASS_NAME, methodName, "529", [pl.size])
    }
}

class ArrayInputStream <: InputStream {
    private let data: Iterator<Byte>
    private var offset: Int64 = 0
    private var remain: Int64
    public prop remainLength: Int64 {
        get() {
            remain
        }
    }
    init(data: Array<Byte>) {
        this.data = data.iterator()
        this.remain = data.size
    }
    init(data1: Array<Byte>, data2: Array<Byte>) {
        this.data = data1 |> concat<Byte>(data2)
        this.remain = data1.size + data2.size
    }
    private func forward(i: Int64): Unit {
        offset += i
        remain -= i
    }
    public func read(buf: Array<Byte>): Int64 {
        let readable = min(buf.size, remain)
        for (i in 0..readable) {
            buf[i] = data.next()()
        }
        forward(readable)
        readable
    }
    public func readFully(buf: Array<Byte>): Int64 {
        let readable = min(buf.size, remain)
        for (i in 0..readable) {
            buf[i] = data.next()()
        }
        forward(readable)
        if (buf.size > readable) {
            throw IllegalStateException("EOF")
        }
        readable
    }
    func readUInt16(): Int64 {
        let short: Int64 = Int64(data.next()()) << 8 | Int64(data.next()())
        forward(2)
        short
    }
    func readByte(): Byte {
        let byte = data.next()()
        forward(1)
        byte
    }
}

class PipedStream <: IOStream & Resource {
    let fromSocket = ByteArrayStream()
    let toClient = ByteArrayStream()
    let semaphore = Semaphore(0)
    let lock = Monitor()
    var closed = false
    public func read(buf: Array<Byte>): Int64 {
        synchronized(lock) {
            if (toClient.remainLength > 0) {
                return toClient.read(buf)
            }
            toClient.clear()
            lock.wait()
            if (Thread.currentThread.hasPendingCancellation || closed) {
                throw IllegalStateException(
                    "thread cancel: ${Thread.currentThread.hasPendingCancellation}, socket closed: ${closed}")
            }
            return toClient.read(buf)
        }
    }
    public func write(buf: Array<Byte>): Unit {
        synchronized(lock) {
            fromSocket.write(buf)
        }
    }
    public func flush(): Unit {
        synchronized(lock) {
            fromSocket.copyTo(toClient)
            fromSocket.clear()
            lock.notify()
        }
    }
    public func close() {
        synchronized(lock) {
            closed = true
            lock.notify()
        }
    }
    public func isClosed(): Bool {
        synchronized(lock) {
            closed
        }
    }
}
