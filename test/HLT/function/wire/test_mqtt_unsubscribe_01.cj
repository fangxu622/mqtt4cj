// 3rd_party_lib:mqtt4cj/build/release/mqtt4cj
// 3rd_party_lib_ohos:mqtt4cj/build/aarch64-linux-ohos/release/mqtt4cj
from mqtt4cj import mqttv3.*
from std import io.*

@Test
public class Tester {
    @TestCase
    func t1(): Unit {
        let arr = ByteArrayStream()
        arr.write(0, 156)
        arr.write(0, 3)
        arr.write(b"asd")
        let bytes = arr.bytes()
        println(bytes.size)
        let msg = MqttUnsubscribe(bytes)
        let str = #"UNSUBSCRIBE names:["asd"]"#
        @PowerAssert(msg.toString() == str)
        @Assert(msg.getPayload(), bytes[2..])
    }
    @TestCase
    func t2(): Unit {
        let arr = ByteArrayStream()
        let msg = MqttUnsubscribe(["asd"])
        let str = #"UNSUBSCRIBE names:["asd"]"#
        @PowerAssert(msg.toString() == str)
        @PowerAssert(msg.getPayload() == [0, 3, 97, 115, 100])
    }
    @TestCase
    func t3(): Unit {
        let arr = ByteArrayStream()
        let msg = MqttUnsubscribe(["asd"])
        let str = #"UNSUBSCRIBE names:["asd"]"#
        @PowerAssert(msg.toString() == str)
        @PowerAssert(msg.isMessageIdRequired() == true)
        @PowerAssert(msg.getKey() == "0")
        @PowerAssert(msg.getType() == 10)

        // msg.setToken()
        // @PowerAssert(msg.getToken() == )

        @PowerAssert(msg.getPayload() == [0, 3, 97, 115, 100])

        @PowerAssert(msg.getHeader() == [162, 7, 0, 0])
    }
}
