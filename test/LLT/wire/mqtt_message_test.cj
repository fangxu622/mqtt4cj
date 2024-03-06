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
        let msg = MqttReceivedMessage()
        msg.setMessageId(65)
        @PowerAssert(msg.getMessageId() == 65)
        msg.setDuplicate(false)
        @PowerAssert(msg.isDuplicate() == false)
        msg.setPayload([192, 168, 0, 1])
        // @PowerAssert(msg.getPayload() == [192, 168, 0, 1])
        let bytes: Array<UInt8> = msg.getPayload()
        @PowerAssert(bytes == [192, 168, 0, 1])
        msg.clearPayload()
        @PowerAssert(msg.getPayload() == [])
        msg.setId(56)
        @PowerAssert(msg.getMessageId() == 56)
    }
    @TestCase
    func t2(): Unit {
        var expect = try {
            MqttMessage.validateQos(-1)
            false
        } catch (e: IllegalArgumentException) {
            true
        }
        @PowerAssert(expect)
        expect = try {
            MqttMessage.validateQos(3)
            false
        } catch (e: IllegalArgumentException) {
            true
        }
        @PowerAssert(expect)
        
        // let msg = MqttMsg()
        // msg.setMutable(false)
        // expect = try {
        //     msg.setDuplicate(false)
        //     false
        // } catch (e: IllegalStateException) {
        //     true
        // }
        // @PowerAssert(expect)
        // expect = try {
        //     msg.setPayload([])
        //     false
        // } catch (e: IllegalStateException) {
        //     true
        // }
        // @PowerAssert(expect)
        // expect = try {
        //     msg.clearPayload()
        //     false
        // } catch (e: IllegalStateException) {
        //     true
        // }
        // @PowerAssert(expect)
        // expect = try {
        //     msg.setRetained(false)
        //     false
        // } catch (e: IllegalStateException) {
        //     true
        // }
        // @PowerAssert(expect)
        // expect = try {
        //     msg.setQos(1)
        //     false
        // } catch (e: IllegalStateException) {
        //     true
        // }
        // @PowerAssert(expect)
    }
}
// class MqttMsg <: MqttMessage {
//     func setMutable(b: Bool): Unit {
//         super.setMutable(b)
//     }
// }
