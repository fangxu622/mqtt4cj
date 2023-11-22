// EXEC: cjc %import-path %L %l %f 
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import time.*
from std import sync.*

main(): Int64 {
    let tester = Tester()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class Tester {
    @TestCase
    public func t1(): Unit {
        let store = CommsTokenStore("cilentid1")
        let mqtttoken = MqttToken("cilentid1")
        let head: Array<Byte> = [64, 4, 108, 111, 118, 101]
        let data: MqttPersistentData = MqttPersistentData("datakey", head, 0, head.size, None, 0, 0)
        let msg = MqttWireMessage.createWireMessage(data)
        let key = msg.getKey()
        // store.saveToken(mqtttoken)
        @PowerAssert(key == "27759")
    }
    @TestCase
    public func t5(): Unit {
        let store: CommsTokenStore = CommsTokenStore("cilentid1")

        let message: MqttPingReq = MqttPingReq()
        @PowerAssert(store.getToken(message).isNone())
        @PowerAssert(store.getToken("key").isNone())
        store.removeToken(message)
        store.removeToken(None<MqttWireMessage>)
        store.removeToken("key")
        store.removeToken(None<String>)

        store.open()

        let outstandingDelTokens: Array<MqttDeliveryToken> = store.getOutstandingDelTokens()
        @PowerAssert(outstandingDelTokens.size == 0)

        let outstandingTokens = store.getOutstandingTokens()
        @PowerAssert(outstandingTokens.size == 0)

        store.clear()

        @PowerAssert(store.count() == 0)

        @PowerAssert(store.toString() == "")
    }
}
