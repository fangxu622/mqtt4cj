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

    public func read(): Int64 {
        let i: Byte = readFirstByte(input, [0u8])
        counter++
        return Int64(i)
    }

    public func getCounter(): Int64 {
        return counter
    }

    public func resetCounter(): Unit {
		counter = 0
	}
}
