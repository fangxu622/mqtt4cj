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
    public func t3(): Unit {
        let mqtttoken = MqttToken("cilentid1")
        @PowerAssert(mqtttoken.getException().isNone())
        @PowerAssert(mqtttoken.isComplete() == false)
        @PowerAssert(mqtttoken.getClient().isNone())
        @PowerAssert(mqtttoken.getTopics().isNone())
        @PowerAssert(mqtttoken.getMessageId() == 0)
        @PowerAssert(mqtttoken.getGrantedQos().toString() == "[]")
        @PowerAssert(mqtttoken.getSessionPresent() == false)
        @PowerAssert(mqtttoken.getResponse().isNone())

        // mqtttoken.waitForCompletion()
        try {
            mqtttoken.waitForCompletion(Duration.second)
        } catch (e: MqttException) {
            @PowerAssert(e.toString() == "Timed out waiting for a response from the server (32000)")
        }

        mqtttoken.setActionCallback(MyActionListener())
        let mqttToken = MqttToken("cilentid1")
        mqtttoken.getActionCallback()?.onSuccess(mqttToken)
        mqtttoken.getActionCallback()?.onFailure(mqttToken, Exception())

        mqtttoken.setUserContext("userContext: Any")
        @PowerAssert("${mqtttoken.getUserContext().getOrThrow() as ToString}" == "Some(userContext: Any)")

        @PowerAssert(mqtttoken.toString() == "MqttToken")
    }
    @TestCase
    public func t4(): Unit {
        let tokon1 = MqttDeliveryToken("clientid2")
        let arr = b"asd"
        tokon1.internalTok.setMessage(MqttMessage(arr))
        @PowerAssert(tokon1.getMessage().getOrThrow().getPayload() == arr)
        // @PowerAssert(refEq(tokon1.getMessage(), arr) == false)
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
