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
        let mqttAck = MqttPingResp()
        @PowerAssert(mqttAck.getKey() == "Ping")
        @PowerAssert(mqttAck.isMessageIdRequired() == false)
        @PowerAssert(mqttAck.getHeader() == [208, 0])
    }

}
