// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import io.*

main(): Int64 {
    let tester = Tester()
    tester.t1()
    tester.t2()
    tester.t3()
    tester.t4()
    tester.t5()
    tester.t6()
    tester.t7()
    tester.t8()
    tester.t9()
    tester.t10()
    tester.t11()
    tester.t12()
    tester.t13()
    tester.t14()
    0
}

@Test
public class Tester {
    @TestCase
    func t1(): Unit {
        let arr = ByteArrayStream()
        arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        @PowerAssert(mqttAck.toString() == "CONNACK msgId 0 session present:false return code: 111")

        @PowerAssert(mqttAck.getKey() == "Con")

        @PowerAssert(mqttAck.getHeader() == [32, 0])
    }

    @TestCase
    func t2(): Unit {
        let arr = ByteArrayStream()
        arr.write(16u8, 16u8) // type and count
        let aArrays = [
            0u8,
            4u8,
            108u8,
            111u8,
            118u8,
            101u8,
            108u8,
            111u8,
            118u8,
            101u8,
            0u8,
            4u8,
            108u8,
            111u8,
            118u8,
            101u8
        ]
        arr.write(aArrays)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        @PowerAssert(mqttAck.toString() == "CONNECT clientId love keepAliveInterval 30309")
        @PowerAssert(mqttAck.getKey() == "Con")
        @PowerAssert(mqttAck.getHeader() == [16, 10, 0, 0, 118, 101])
    }

    @TestCase
    func t3(): Unit {
        let arr = ByteArrayStream()
        let aArrays = [48u8, 5u8, 0u8, 3u8, 97u8, 115u8, 100u8] // println(b"\u{0}\u{3}asd")
        arr.write(aArrays)
        let bytes = arr.bytes()

        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        let str = #"PUBLISH qos:0 retained:false dup:false topic:"asd" payload:[hex: utf8:"" length:0]"#
        @PowerAssert(mqttAck.toString() == str)
        @PowerAssert(mqttAck.getHeader() == [48, 5, 0, 3, 97, 115, 100])
    }

    @TestCase
    func t4(): Unit {
        let arr = ByteArrayStream()
        arr.write(64u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        @PowerAssert(mqttAck.toString() == "PUBACK msgId 27759")
        @PowerAssert(mqttAck.getHeader() == [64, 2, 108, 111])
    }

    @TestCase
    func t5(): Unit {
        let arr = ByteArrayStream()
        arr.write(80u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        @PowerAssert(mqttAck.toString() == "PUBREC msgId 27759")
        @PowerAssert(mqttAck.getHeader() == [80, 2, 108, 111])
    }

    @TestCase
    func t6(): Unit {
        let arr = ByteArrayStream()
        arr.write(96u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        @PowerAssert(mqttAck.toString() == "PUBREL msgId 27759")
        @PowerAssert(mqttAck.getHeader() == [98, 2, 108, 111])
    }

    @TestCase
    func t7(): Unit {
        let arr = ByteArrayStream()
        arr.write(112u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        @PowerAssert(mqttAck.toString() == "PUBCOMP msgId 27759")
        @PowerAssert(mqttAck.getHeader() == [112, 2, 108, 111])
    }

    @TestCase
    func t8(): Unit {
        let arr = ByteArrayStream()
        arr.write(128u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        @PowerAssert(mqttAck.toString() == "SUBSCRIBE names:[] qos:[]")
        @PowerAssert(mqttAck.getHeader() == [130, 32, 108, 111])
    }

    @TestCase
    func t9(): Unit {
        let arr = ByteArrayStream()
        arr.write(144u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        @PowerAssert(mqttAck.toString() == "SUBACK msgId 27759 granted Qos 118 101")
        @PowerAssert(mqttAck.getHeader() == [144, 0])
    }

    @TestCase
    func t10(): Unit {
        let arr = ByteArrayStream()
        arr.write(160u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        @PowerAssert(mqttAck.toString() == "UNSUBSCRIBE names:[]")
        @PowerAssert(mqttAck.getHeader() == [162, 2, 108, 111])
    }

    @TestCase
    func t11(): Unit {
        let arr = ByteArrayStream()
        arr.write(176u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        @PowerAssert(mqttAck.toString() == "UNSUBACK msgId 27759")
        @PowerAssert(mqttAck.getHeader() == [176, 0])
    }
    
    @TestCase
    func t12(): Unit {
        let arr = ByteArrayStream()
        arr.write(192u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        @PowerAssert(mqttAck.toString() == "PINGREQ")
        @PowerAssert(mqttAck.getHeader() == [192, 0])
    }
        
    @TestCase
    func t13(): Unit {
        let arr = ByteArrayStream()
        arr.write(208u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        @PowerAssert(mqttAck.toString() == "PINGRESP msgId 0")
        @PowerAssert(mqttAck.getHeader() == [208, 0])
    }

    @TestCase
    func t14(): Unit {
        let arr = ByteArrayStream()
        arr.write(224u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        @PowerAssert(mqttAck.toString() == "DISCONNECT")
        @PowerAssert(mqttAck.getHeader() == [224, 0])
    }

}
