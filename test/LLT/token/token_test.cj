// EXEC: cjc %import-path %L %l %f 
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import time.*

main(): Int64 {
    let tester = Tester()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class Tester {
    @TestCase
    public func t2(): Unit {
        let token: Token = Token("")
        token.setMessageID(12)
        @PowerAssert(token.getMessageID() == 12)

        @PowerAssert(token.isComplete() == false)

        @PowerAssert(token.checkResult() == true)

        token.setException(MqttException(404))
        @PowerAssert(token.getException().getOrThrow().toString() == "MqttException (404)")

        try {
            token.checkResult()
            throw Exception("checkResult")
        } catch (e: MqttException) {
            @PowerAssert("MqttException (404)" == e.toString())
        }

        token.setActionCallback(MyActionListener())
        let callback: IMqttActionListener = token.getActionCallback().getOrThrow()
        let mqttToken = MqttToken("cilentid1")
        callback.onSuccess(mqttToken)
        callback.onFailure(mqttToken, Exception())

        try {
            token.waitForCompletion()
            throw Exception("waitForCompletion")
        } catch (e: MqttException) {
            @PowerAssert("MqttException (404)" == e.toString())
        }
        try {
            token.waitForCompletion(Duration.second * 123)
            throw Exception("waitForCompletion123")
        } catch (e: MqttException) {
            @PowerAssert("MqttException (404)" == e.toString())
        }
        try {
            token.waitUntilSent()
            throw Exception("waitUntilSent")
        } catch (e: MqttException) {
            @PowerAssert("MqttException (404)" == e.toString())
        }

        @PowerAssert(token.getClient().isNone())

        let msg: MqttMessage = MqttMessage(b"message-payload")
        token.setMessage(msg)
        @PowerAssert(token.getMessage().getOrThrow().toString() == "message-payload")

        @PowerAssert(token.getWireMessage().isNone())

        token.setTopics(["topic1", "topic2"])
        @PowerAssert(token.getTopics() == Some(["topic1", "topic2"]))

        token.setUserContext("userContext: Any")
        @PowerAssert((token.getUserContext().getOrThrow() as String) == Some("userContext: Any"))

        token.setKey("tokenkey")
        @PowerAssert(token.getKey() == "tokenkey")

        token.setNotified(false)
        @PowerAssert(token.isNotified() == false)

        @PowerAssert(token.toString() == "key=tokenkey ,topics=[topic1, topic2] ,usercontext=userContext: Any ,isComplete=false ,isNotified=false ,exception=MqttException (404) ,actioncallback=ActionCallback")

        @PowerAssert(token.getGrantedQos() == [])

        @PowerAssert(token.getSessionPresent() == false)

        @PowerAssert(token.getResponse().isNone())

        token.reset()
    }
}

class MyActionListener <: IMqttActionListener {
    public func onSuccess(asyncActionToken: IMqttToken): Unit {
        println("onSuccess")
    }
    public func onFailure(asyncActionToken: IMqttToken, e: Exception): Unit {
        println("onFailure")
    }
}
