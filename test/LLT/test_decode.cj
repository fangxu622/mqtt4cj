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
    let test = decodeTest()
    test.test1()
    test.test2()
    test.test3()
    return 0
}

@Test
public class decodeTest {
    @TestCase
    public func test1(): Unit {
        //正常
        var flag = 0
        var arr = "测试buffer: ？？？ 测试Array<UInt8>其他"
        var stream = ByteArrayStream()
        stream.write([0])
        stream.write(UInt8(arr.size))
        stream.write(arr.toArray())
        try {
            MqttWireMessage.decodeUTF8(stream)
        } catch (e: MqttException) {
            flag = 1
        }
        @Assert(flag, 0)
    }

    @TestCase
    public func test2(): Unit {
        //包含LowSurrogate字符
        var flag = 1
        var arr = "测试buffer: ？？？ 测试Array<UInt8>其他${'\u{DC00}'}"
        var stream = ByteArrayStream()
        stream.write([0])
        stream.write(UInt8(arr.size))
        stream.write(arr.toArray())
        try {
            MqttWireMessage.decodeUTF8(stream)
        } catch (e: MqttException) {
            flag = 0
        }
        @Assert(flag, 0)
    }

    @TestCase
    public func test3(): Unit {
        var flag = 1
        try {
            MqttWireMessage.validateVariableByteInt(-1)
        } catch (e: IllegalArgumentException) {
            flag = 0
        }
        @Assert(flag, 0)
    }

    @TestCase
    public func test4(): Unit {
        //包含ISOControl字符
        var flag = 1
        var arr = "测试buffer: ？？？ ${Char(17)}测试Array<UInt8>其他"
        var stream = ByteArrayStream()
        stream.write([0])
        stream.write(UInt8(arr.size))
        stream.write(arr.toArray())
        try {
            MqttWireMessage.decodeUTF8(stream)
        } catch (e: MqttException) {
            flag = 0
        }
        @Assert(flag, 0)
    }
}
