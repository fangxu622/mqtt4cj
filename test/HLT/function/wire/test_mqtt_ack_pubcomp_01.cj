// 3rd_party_lib:mqtt4cj/build/release/mqtt4cj
// 3rd_party_lib_ohos:mqtt4cj/build/aarch64-linux-ohos/release/mqtt4cj
from mqtt4cj import mqttv3.*
from std import io.*

@Test
public class Tester {
    @TestCase
    func t1(): Unit {
        let arr = ByteArrayStream()
        arr.write(108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        @PowerAssert(bytes.toString() == "[108, 111, 118, 101]")

        let mqttAck = MqttPubComp(bytes)
        @PowerAssert(mqttAck.getMessageId() == 27759)
        @PowerAssert(mqttAck.getHeader() == [112, 2, 108, 111])
    }

    @TestCase
    func t2(): Unit {
        try {
            let mqttAck = MqttPubComp([])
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

        let mqttAck = MqttPubComp(mqttPublish)
        @PowerAssert(mqttAck.getMessageId() == 125)
    }

    @TestCase
    func t4(): Unit {
        let mqttAck = MqttPubComp(125)
        @PowerAssert(mqttAck.getMessageId() == 125)
    }
}
