// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import log.*
from std import unittest.*
from std import unittest.testmacro.*
from std import io.*

main(): Int64 {
    let test = mqttTopicTest()
    test.topicTest1()
    test.topicTest2()
    test.topicTest3()
    test.topicTest4()
    test.topicTest5()
    test.topicTest6()
    test.topicTest7()
    test.topicTest8()
    test.topicTest9()
    test.topicTest10()
    test.topicTest11()
    test.topicTest12()
    return 0
}

@Test
public class mqttTopicTest {
    @TestCase
    public func topicTest1(): Unit {
        let topics = [
            "+",
            "+/+",
            "+/foo",
            "+/tennis/#",
            "foo/+",
            "foo/+/bar",
            "/+",
            "/+/sport/+/player1",
            "#",
            "/#",
            "sport/#",
            "sport/tennis/#"
        ]
        for (topic in topics) {
            MqttTopic.validate(topic, true)
        }
    }

    @TestCase
    public func topicTest2(): Unit {
        let pairs = [
            ["+/+", "sport/hockey"],
            ["/+", "/sport"],
            ["sport/tennis/player1/#", "sport/tennis/player1"],
            ["sport/tennis/player1/#", "sport/tennis/player1/ranking"],
            ["sport/tennis/player1/#", "sport/tennis/player1/score/wimbledon"],
            ["sport/#", "sport"],
            ["#", "sport/tennis/player1"],
            ["sport/tennis/player1/#", "sport/tennis/player1//wimbledon"],
            ["sport/+/player1/#", "sport/tennis/player1/wimbledon"],
            ["sport/+/player1/#", "sport/soccer/player1/UEFA"]
        ]
        for (pair in pairs) {
            @Assert(MqttTopic.isMatched(pair[0], pair[1]), true)
        }
    }

    @TestCase
    public func topicTest3(): Unit {
        let pairs = [
            ["+/+", "/sport"],
            ["+/+", "a/b/c"],
            ["/sport/+", "/sport/"],
            ["sport/tennis/player1/#", "sport/tennis/player2"],
            ["sport1/#", "sport2"],
            ["sport/tennis1/player/#", "sport/tennis2/player"],
            ["sport//tennis/player1/#", "sport/tennis/player1//wimbledon"]
        ]
        for (pair in pairs) {
            @Assert(MqttTopic.isMatched(pair[0], pair[1]), false)
        }
    }

    @TestCase
    public func topicTest4(): Unit {
        try {
            MqttTopic.validate("sport/tennis#", true)
        } catch (e: IllegalArgumentException) {
            @PowerAssert(e.toString() ==
            "IllegalArgumentException: Invalid usage of multi-level wildcard in topic string: sport/tennis#")
            return
        }
    }

    @TestCase
    public func topicTest5(): Unit {
        MqttTopic.validate("sport/tennis/#", true)
    }

    @TestCase
    public func topicTest6(): Unit {
        try {
            MqttTopic.validate("sp#ort/te#nnis#", true)
        } catch (e: IllegalArgumentException) {
            @PowerAssert(e.toString() ==
            "IllegalArgumentException: Invalid usage of multi-level wildcard in topic string: sp#ort/te#nnis#")
            return
        }
    }

    @TestCase
    public func topicTest7(): Unit {
        try {
            MqttTopic.validate("sport/tennis/#/ranking", true)
        } catch (e: IllegalArgumentException) {
            @PowerAssert(e.toString() ==
            "IllegalArgumentException: Invalid usage of multi-level wildcard in topic string: sport/tennis/#/ranking")
            return
        }
    }

    @TestCase
    public func topicTest8(): Unit {
        try {
            MqttTopic.validate("sport+", true)
        } catch (e: IllegalArgumentException) {
            @PowerAssert(e.toString() ==
            "IllegalArgumentException: Invalid usage of single-level wildcard in topic string 'sport+'!")
            return
        }
    }

    @TestCase
    public func topicTest9(): Unit {
        try {
            MqttTopic.validate("sport/+aa", true)
        } catch (e: IllegalArgumentException) {
            @PowerAssert(e.toString() ==
            "IllegalArgumentException: Invalid usage of single-level wildcard in topic string 'sport/+aa'!")
            return
        }
    }

    @TestCase
    public func topicTest10(): Unit {
        try {
            MqttTopic.validate("sport/#/ball/+/aa", true)
        } catch (e: IllegalArgumentException) {
            @PowerAssert(e.toString() ==
            "IllegalArgumentException: Invalid usage of multi-level wildcard in topic string: sport/#/ball/+/aa")
            return
        }
    }

    @TestCase
    public func topicTest11(): Unit {
        try {
            MqttTopic.validate("", true)
        } catch (e: IllegalArgumentException) {
            @PowerAssert(e.toString() ==
            "IllegalArgumentException: Invalid topic length, should be in range[1, 65535]!")
            return
        }
    }

    @TestCase
    public func topicTest12(): Unit {
        try {
            MqttTopic.validate("sport/#/ball/+/aa", false)
        } catch (e: IllegalArgumentException) {
            @PowerAssert(e.toString() ==
            "IllegalArgumentException: The topic name MUST NOT contain any wildcard characters (#+)")
            return
        }
    }
}
