// 3rd_party_lib:mqtt4cj/build/release/mqtt4cj
// 3rd_party_lib_ohos:mqtt4cj/build/aarch64-linux-ohos/release/mqtt4cj
from mqtt4cj import mqttv3.*
from std import io.*

@Test
public class Tester {
    @TestCase
    func t1(): Unit {
        let mqttConnect = MqttPingReq()
        @Assert(mqttConnect.toString(), "PINGREQ")
        @Assert(mqttConnect.isMessageIdRequired(), false)
        @Assert(mqttConnect.getKey(), "Ping")
        @Assert(mqttConnect.getHeader().toString(), "[192, 0]")
    }
}
