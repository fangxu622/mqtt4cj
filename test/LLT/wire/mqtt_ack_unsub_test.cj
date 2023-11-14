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

        let mqttAck = MqttUnsubAck(bytes)
        @PowerAssert(mqttAck.getMessageId() == 27759)
        @PowerAssert(mqttAck.getHeader() == [176, 0])
    }

    @TestCase
    func t2(): Unit {
        try {
            let mqttAck = MqttUnsubAck([])
        } catch (e: MqttException) {
            println(e.getMessage())
            // @PowerAssert(e.getMessage() == "MqttException")
            return
        }
        throw Exception()
    }
}
