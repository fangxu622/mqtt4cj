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
        // let short = Int64.parse("0x${data.next()().format("x")}${data.next()().format("x")}")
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

class PipedStream <: IOStream {
    let fromSocket = ByteArrayStream()
    let toClient = ByteArrayStream()
    let semaphore = Semaphore(0)
    let lock = Monitor()
    public func read(buf: Array<Byte>): Int64 {
        synchronized(lock) {
            if (toClient.remainLength > 0) {
                return toClient.read(buf)
            }
            toClient.clear()
            lock.wait()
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
}
