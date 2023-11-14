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
    0
}

@Test
public class Tester {
    @TestCase
    func t1(): Unit {
        let arr = ByteArrayStream()
        arr.write(108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        @PowerAssert(bytes.toString() == "[108, 111, 118, 101]")

        let mqttAck = MqttPubRec(bytes)
        @PowerAssert(mqttAck.getMessageId() == 27759)
        @PowerAssert(mqttAck.getHeader() == [80, 2, 108, 111])
    }

    @TestCase
    func t2(): Unit {
        try {
            let mqttAck = MqttPubRec([])
        } catch (e: MqttException) {
            @PowerAssert(e.getMessage() == "MqttException")
            return
        }
        throw Exception()
    }

    @TestCase
    func t3(): Unit {
        let msg = MqttMessage(b"asd")
        let mqttPublish = MqttPublish("mymsg", msg)
        mqttPublish.setMessageId(125)

        let mqttAck = MqttPubRec(mqttPublish)
        @PowerAssert(mqttAck.getMessageId() == 125)
    }
}
