// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import log.*
from std import unittest.*
from std import unittest.testmacro.*
from std import io.*
from encoding import hex.*
from std import convert.*
from encoding import base64.*

main(): Int64 {
    let test = dataTest()
    test.logTest3()
    // test.logTest4()

    return 0
}

@Test
public class dataTest {
    @TestCase
    public func logTest1(): Unit {
        let data = [10u8, 20u8]
        let uint8Array = data.slice(0, 2)
        var msgId = Int64.parse("0x" + toHexString(uint8Array))
        print(msgId)
    }

    @TestCase
    public func logTest2(): Unit {
        var array = Array<UInt8>([10, 20])
        let input = ByteArrayStream()

        input.write(array)

        println(input.length)
        println(input.remainLength)
        // print(input.capacity)
        let shortArray: Array<UInt8> = [0u8, 0u8]

        input.read(shortArray[..1])
        println("3333333")
        println(input.length)
        println(input.remainLength)
        let otr = input.read(shortArray[1..2])
        println(otr)
        println("444")
        println(input.length)
        println(input.remainLength)
        println(shortArray)
    }

    @TestCase
    public func logTest3(): Unit {
        let arrayStream: ByteArrayStream = ByteArrayStream()
        encodeUTF8(arrayStream, "love")
        println(arrayStream.bytes()) // [0, 4, 108, 111, 118, 101]

        let ss = decodeUTF8(arrayStream)
        println(ss)
    }
}

public func encodeUTF8(outStream: ByteArrayStream, stringToEncode: String) {
    try {
        let encodedString = stringToEncode.toArray()
        let byte1 = UInt8((encodedString.size.unsignedRightShift(8)) & 0xFF)
        let byte2 = UInt8((encodedString.size.unsignedRightShift(0)) & 0xFF)

        outStream.write(byte1)
        outStream.write(byte2)
        outStream.write(encodedString)
    } catch (ex: IllegalArgumentException) {
        throw MqttException(ex)
    }
}

public func decodeUTF8(input: ByteArrayStream): String {
    let encodedLength: Int64
    try {
        let uint8Array = readUInt16(input)
        encodedLength = Int64.parse("0x" + toHexString(uint8Array))

        var encodedString: Array<UInt8> = Array<UInt8>(encodedLength, item: 0)
        input.read(encodedString)
        let output: String = String.fromUtf8(encodedString)
        // validateUTF8String(output)
        return output
    } catch (ex: IllegalArgumentException) {
        throw MqttException(ex)
    }
}
extend Int64 {
    @OverflowWrapping
    func unsignedRightShift(n: Int64): Int64 {
        if (this < 0) {
            Int64(UInt64(this) >> n)
        } else {
            this >> n
        }
    }
}

func readUInt16(input: InputStream): Array<UInt8> {
    let shortArray: Array<UInt8> = [0u8, 0u8]
    input.read(shortArray[..1])
    input.read(shortArray[1..2])
    return shortArray
}
