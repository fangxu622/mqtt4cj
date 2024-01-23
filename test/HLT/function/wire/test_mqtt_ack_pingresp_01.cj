// 3rd_party_lib:mqtt4cj/build/release/mqtt4cj
// 3rd_party_lib_ohos:mqtt4cj/build/aarch64-linux-ohos/release/mqtt4cj
from mqtt4cj import mqttv3.*
from std import io.*

@Test
public class Tester {
    @TestCase
    func t1(): Unit {
        let mqttAck = MqttPingResp()
        @PowerAssert(mqttAck.getKey() == "Ping")
        @PowerAssert(mqttAck.isMessageIdRequired() == false)
        @PowerAssert(mqttAck.getHeader() == [208, 0])
    }

}
