// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import io.*

main(): Int64 {
    let tester = Tester()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class Tester {
    @TestCase
    func t1(): Unit {
        let msg = MqttMessage(b"asd")
        let mqttPublish = MqttPublish("mymsg", msg)
        mqttPublish.setMessageId(125)
        mqttPublish.setDuplicate(true)

        let str = #"PUBLISH qos:1 msgId:125 retained:false dup:true topic:"mymsg" payload:[hex:617364 utf8:"asd" length:3]"#
        @PowerAssert(mqttPublish.toString() == str)
        @PowerAssert(mqttPublish.isMessageIdRequired() == true)
        @PowerAssert(mqttPublish.getMessage().toString() == "asd")
        @PowerAssert(mqttPublish.getKey() == "125")
        @PowerAssert(mqttPublish.getTopicName() == "mymsg")
        @PowerAssert(mqttPublish.getType() == 3)

        // mqttPublish.setToken()
        // @PowerAssert(mqttPublish.getToken() == )

        @PowerAssert(mqttPublish.getPayload() == [97, 115, 100])
        @PowerAssert(mqttPublish.getPayloadLength() == 3)

        @PowerAssert(mqttPublish.getHeader() == [58, 12, 0, 5, 109, 121, 109, 115, 103, 0, 125])
        @PowerAssert(mqttPublish.getHeaderBytes() == [58, 12, 0, 5, 109, 121, 109, 115, 103, 0, 125])
        @PowerAssert(mqttPublish.getHeaderOffset() == 0)
        @PowerAssert(mqttPublish.getHeaderLength() == 11)
    }
    @TestCase
    func t2(): Unit {
        let mqttPublish = MqttPublish(1, b"\u{0}\u{3}asd")
        mqttPublish.setMessageId(125)
        mqttPublish.setDuplicate(true)

        let str = #"PUBLISH qos:0 retained:true dup:true topic:"asd" payload:[hex: utf8:"" length:0]"#
        @PowerAssert(mqttPublish.toString() == str)
        @PowerAssert(mqttPublish.isMessageIdRequired() == true)
        @PowerAssert(mqttPublish.getMessage().toString() == "")
        @PowerAssert(mqttPublish.getKey() == "125")
        @PowerAssert(mqttPublish.getTopicName() == "asd")
        @PowerAssert(mqttPublish.getType() == 3)

        // mqttPublish.setToken()
        // @PowerAssert(mqttPublish.getToken() == )

        @PowerAssert(mqttPublish.getPayload() == [])
        @PowerAssert(mqttPublish.getPayloadLength() == 0)

        @PowerAssert(mqttPublish.getHeader() == [57, 5, 0, 3, 97, 115, 100])
        @PowerAssert(mqttPublish.getHeaderBytes() == [57, 5, 0, 3, 97, 115, 100])
        @PowerAssert(mqttPublish.getHeaderOffset() == 0)
        @PowerAssert(mqttPublish.getHeaderLength() == 7)
    }
    @TestCase
    func t3(): Unit {
        println(0b11 >> 1 & 0x03)
        let mqttPublish = MqttPublish(8, b"\u{0}\u{3}asd")
        @PowerAssert(mqttPublish.getMessage().getQos() == 0)
        @PowerAssert(mqttPublish.getMessage().isRetained() == false)
        @PowerAssert(mqttPublish.getMessage().isDuplicate() == true)
        @PowerAssert(mqttPublish.getMessage().getPayload() == [])
        @PowerAssert(mqttPublish.getMessageId() == 0)
        @PowerAssert(mqttPublish.getTopicName() == "asd")
        let mqttPublish2 = MqttPublish(0b11, b"\u{0}\u{3}asd\u{0}\u{9}abc")
        @PowerAssert(mqttPublish2.getMessage().getQos() == 1)
        @PowerAssert(mqttPublish2.getMessage().isRetained() == true)
        @PowerAssert(mqttPublish2.getMessage().isDuplicate() == false)
        @PowerAssert(mqttPublish2.getMessage().getPayload() == [97,98,99])
        @PowerAssert(mqttPublish2.getMessageId() == 9)
        @PowerAssert(mqttPublish2.getTopicName() == "asd")
    }
}
