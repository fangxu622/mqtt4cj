// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import io.*

main(): Int64 {
    let tester = Tester()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class Tester {
    @TestCase
    func t1(): Unit {
        let arr = ByteArrayStream()
        arr.write(0, 156)
        for (i in 0..10) {
            arr.write(0, 4)
            arr.write("asd${i}".toArray())
            arr.write(UInt8(i % 3))
        }
        let bytes = arr.bytes()
        println(bytes.size)
        let msg = MqttSubscribe(bytes)
        let str = #"SUBSCRIBE names:["asd0", "asd1", "asd2", "asd3", "asd4", "asd5", "asd6", "asd7", "asd8", "asd9"] qos:[0, 1, 2, 0, 1, 2, 0, 1, 2, 0]"#
        @Assert(msg.toString(), str)
        @Assert(msg.getPayload(), bytes[2..])
        @Assert(msg.isRetryable())
    }
    @TestCase
    func t2(): Unit {
        let arr = ByteArrayStream()
        let msg = MqttSubscribe(["asd", "qwe"], [0, 1])
        let str = #"SUBSCRIBE names:["asd", "qwe"] qos:[0, 1]"#
        @Assert(msg.toString(), str)
        @PowerAssert(msg.getPayload() == [0, 3, 97, 115, 100, 0, 0, 3, 113, 119, 101, 1])
        @Assert(msg.isRetryable())
    }
    @TestCase
    func t3(): Unit {
        let arr = ByteArrayStream()
        let msg = MqttSubscribe(["asd", "qwe"], [0, 1])
        let str = #"SUBSCRIBE names:["asd", "qwe"] qos:[0, 1]"#
        @PowerAssert(msg.toString() == str)
        @PowerAssert(msg.isMessageIdRequired() == true)
        @PowerAssert(msg.getKey() == "0")
        @PowerAssert(msg.getType() == 8)

        // msg.setToken()
        // @PowerAssert(msg.getToken() == )

        @PowerAssert(msg.getPayload() == [0, 3, 97, 115, 100, 0, 0, 3, 113, 119, 101, 1])

        @PowerAssert(msg.getHeader() == [130, 14, 0, 0])
    }
}
