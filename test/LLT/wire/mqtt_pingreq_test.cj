// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import io.*

main(): Int64 {
    let tester = Tester()
    tester.t1()
    0
}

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
