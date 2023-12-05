// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import io.*
from std import time.*

main(): Int64 {
    let tester = Tester()
    tester.t1()
    tester.t2()
    tester.t3()
    tester.t4()
    0
}

@Test
public class Tester {
    @TestCase
    func t1(): Unit {
        let aStream = ByteArrayStream()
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
        aStream.write(aArrays)
        let sArray = aStream.bytes()
        @PowerAssert(sArray.toString() == aArrays.toString())
        let mqttConnect = MqttConnect(sArray)
        @PowerAssert(mqttConnect.toString() == "CONNECT clientId love keepAliveInterval 30309")
        @PowerAssert(mqttConnect.isCleanSession() == false)
        @PowerAssert(mqttConnect.getPayload() == [0u8, 4u8, 108u8, 111u8, 118u8, 101u8])
        @PowerAssert(mqttConnect.isMessageIdRequired() == false)
        @PowerAssert(mqttConnect.getKey() == "Con")
        @PowerAssert(mqttConnect.getHeader().toString() == "[16, 10, 0, 0, 118, 101]")
    }

    @TestCase
    func t2(): Unit {
        let charArray: Option<Array<Char>> = ['a', 'b', 'c', '1', '2', '3']
        let mqttConnect = MqttConnect("love", 0, true, Duration.second * 30309, "zyf", charArray, MqttMessage(), "love")
        @Assert(mqttConnect.toString(), "CONNECT clientId love keepAliveInterval 30309")
        @Assert(mqttConnect.isCleanSession(), true)
        @Assert(mqttConnect.getPayload().toString(), "[0, 4, 108, 111, 118, 101, 0, 4, 108, 111, 118, 101, 0, 0, 0, 3, 122, 121, 102, 0, 6, 97, 98, 99, 49, 50, 51]")
        @Assert(mqttConnect.getHeader().toString(), "[16, 31, 0, 206, 118, 101]")
    }

    @TestCase
    func t3(): Unit {
        let charArray: Option<Array<Char>> = ['a', 'b', 'c', '1', '2', '3']
        let mqttConnect = MqttConnect("love", 3, true, Duration.second * 30309, "zyf", charArray, MqttMessage(), "love")
        @Assert(mqttConnect.getHeader().toString(), "[16, 39, 0, 6, 77, 81, 73, 115, 100, 112, 3, 206, 118, 101]")
    }

    @TestCase
    func t4(): Unit {
        let charArray: Option<Array<Char>> = ['a', 'b', 'c', '1', '2', '3']
        let mqttConnect = MqttConnect("love", 4, true, Duration.second * 30309, "zyf", charArray, MqttMessage(), "love")
        @Assert(mqttConnect.getHeader().toString(), "[16, 37, 0, 4, 77, 81, 84, 84, 4, 206, 118, 101]")
    }
}
