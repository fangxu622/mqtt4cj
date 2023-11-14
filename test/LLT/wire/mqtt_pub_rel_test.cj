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
        msg.setQos(1)
        let mqttPublish = MqttPublish("mymsg", msg)
        mqttPublish.setMessageId(125)
        let mqttPubRec = MqttPubRec(mqttPublish)
        let mqttPubRel = MqttPubRel(mqttPubRec)

        mqttPubRel.setMessageId(125)
        mqttPubRel.setDuplicate(true)

        let str = #"PUBREL msgId 125"#
        @PowerAssert(mqttPubRel.toString() == str)
        @PowerAssert(mqttPubRel.isMessageIdRequired() == true)
        // @PowerAssert(mqttPubRel.getMessage().toString() == "asd")
        @PowerAssert(mqttPubRel.getKey() == "125")
        // @PowerAssert(mqttPubRel.getTopicName() == "mymsg")
        @PowerAssert(mqttPubRel.getType() == 6)

        // mqttPubRel.setToken()
        // @PowerAssert(mqttPubRel.getToken() == )

        @PowerAssert(mqttPubRel.getPayload() == [])
        @PowerAssert(mqttPubRel.getPayloadBytes() == [])
        @PowerAssert(mqttPubRel.getPayloadOffset() == 0)
        @PowerAssert(mqttPubRel.getPayloadLength() == 0)

        @PowerAssert(mqttPubRel.getHeader() == [106, 2, 0, 125])
        @PowerAssert(mqttPubRel.getHeaderBytes() == [106, 2, 0, 125])
        @PowerAssert(mqttPubRel.getHeaderOffset() == 0)
        @PowerAssert(mqttPubRel.getHeaderLength() == 4)
    }
    @TestCase
    func t2(): Unit {
        let msg = MqttMessage(b"asd")
        let mqttPubRel = MqttPubRel([0,33])

        mqttPubRel.setMessageId(125)
        mqttPubRel.setDuplicate(true)

        let str = #"PUBREL msgId 125"#
        @PowerAssert(mqttPubRel.toString() == str)
        @PowerAssert(mqttPubRel.isMessageIdRequired() == true)
        // @PowerAssert(mqttPubRel.getMessage().toString() == "asd")
        @PowerAssert(mqttPubRel.getKey() == "125")
        // @PowerAssert(mqttPubRel.getTopicName() == "mymsg")
        @PowerAssert(mqttPubRel.getType() == 6)

        // mqttPubRel.setToken()
        // @PowerAssert(mqttPubRel.getToken() == )

        @PowerAssert(mqttPubRel.getPayload() == [])
        @PowerAssert(mqttPubRel.getPayloadBytes() == [])
        @PowerAssert(mqttPubRel.getPayloadOffset() == 0)
        @PowerAssert(mqttPubRel.getPayloadLength() == 0)

        @PowerAssert(mqttPubRel.getHeader() == [106, 2, 0, 125])
        @PowerAssert(mqttPubRel.getHeaderBytes() == [106, 2, 0, 125])
        @PowerAssert(mqttPubRel.getHeaderOffset() == 0)
        @PowerAssert(mqttPubRel.getHeaderLength() == 4)
    }
}
