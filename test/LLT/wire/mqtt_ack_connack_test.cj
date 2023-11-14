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
        let mqttAck = MqttConnack(bytes)
        @PowerAssert(mqttAck.toString() == "CONNACK msgId 0 session present:false return code: 111")
        @PowerAssert(mqttAck.getSessionPresent() == false)
        @PowerAssert(mqttAck.getReturnCode() == 111)
        @PowerAssert(mqttAck.getKey() == "Con")
        @PowerAssert(mqttAck.isMessageIdRequired() == false)
        @PowerAssert(mqttAck.getHeader() == [32, 0])
    }

    @TestCase
    func t2(): Unit {
        try {
            let mqttAck = MqttConnack([])
        } catch (e: IllegalArgumentException) {
            @PowerAssert(e.toString() == "IllegalArgumentException: init needs two bytes at least")
            return
        }
        throw Exception()
    }
}
