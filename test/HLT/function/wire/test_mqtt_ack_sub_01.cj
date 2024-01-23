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

        let mqttAck = MqttSuback(bytes)
        @PowerAssert(mqttAck.toString() == "SUBACK msgId 27759 granted Qos 118 101")
        @PowerAssert(mqttAck.getMessageId() == 27759)
        @PowerAssert(mqttAck.getGrantedQos().toString() == "[118, 101]")
        @PowerAssert(mqttAck.getHeader() == [144, 0])
    }

    @TestCase
    func t2(): Unit {
        try {
            let mqttAck = MqttSuback([])
        } catch (e: MqttException) {
            @PowerAssert(e.getMessage() == "MqttException")
            return
        }
        throw Exception()
    }

    @TestCase
    func t3(): Unit {
        let arr = ByteArrayStream()
        arr.write(108u8, 111u8)
        let bytes = arr.bytes()
        @PowerAssert(bytes.toString() == "[108, 111]")

        let mqttAck = MqttSuback(bytes)
        @PowerAssert(mqttAck.toString() == "SUBACK msgId 27759 granted Qos")
        @PowerAssert(mqttAck.getMessageId() == 27759)
        @PowerAssert(mqttAck.getGrantedQos().toString() == "[]")
    }
}
