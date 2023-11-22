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
    public func test1(): Unit {
        var flag = false
        let mqtttoken = MqttToken("cilentid1")
        //@PowerAssert(mqtttoken.getException().isNone())
        let fut: Future<Int64> = spawn {
             =>
            mqtttoken.waitForCompletion()
            return 1
        }
        let res: Option<Int64> = fut.get(1000 * 1000 * 1000)
        match (res) {
            case Some(v) => flag = false
            case None => flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test2(): Unit {
        let store: MyToken = MyToken("cilentid1")
        let message = MqttPublish("messgae1", MqttMessage())
        store.testRestoreToken(message)
        let res = store.getToken(message.getMessageId().toString())
        @Assert(res.isSome(), true)
    }

    @TestCase
    public func test3(): Unit {
        let store: MyToken = MyToken("cilentid1")
        let message = MqttPublish("messgae1", MqttMessage())
        store.testRestoreToken(message)
        store.testRestoreToken(message)
        let res = store.getToken(message.getMessageId().toString())
        @Assert(res.isSome(), true)
    }

    @TestCase
    public func test4(): Unit {
        let store: MyToken = MyToken("cilentid1")
        let token = MqttToken("TEST4")
        let message = MqttPublish("messgae1", MqttMessage())
        store.testSaveToken(token, message)
        let res = store.getToken(message.getMessageId().toString())
        @Assert(res.isSome(), true)
    }

    @TestCase
    public func test5(): Unit {
        let store: MyToken = MyToken("cilentid1")
        let token = MqttToken("TEST5")
        let key = ("key1")
        store.testSaveToken(token, key)
        //@Assert(res.isSome(), true)
    }

    @TestCase
    public func test6(): Unit {
        var flag = false
        let store: MyToken = MyToken("cilentid1")
        let token = MqttToken("TEST4")
        let message = MqttPublish("messgae1", MqttMessage())
        store.testQuiesce(MqttException(Exception("test exception")))
        try {
            store.testSaveToken(token, message)
        } catch (e: MqttException) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test7(): Unit {
        let token: MyMqttDeliveryToken = MyMqttDeliveryToken("cilentid1")
        var msg: MqttMessage = MqttMessage([1,0,0,0,1])
        token.testSetMessage(msg)
        var res = token.getMessage().getOrThrow()
        @Assert(refEq(msg,res), true)
    }
}

class MyToken <: CommsTokenStore {
    public init(logContext: String) {
        super(logContext)
    }

    public func testRestoreToken(message: MqttPublish): MqttDeliveryToken {
        this.restoreToken(message)
    }

    public func testSaveToken(token: MqttToken, message: MqttWireMessage): Unit {
        this.saveToken(token, message)
    }

    public func testSaveToken(token: MqttToken, key: String): Unit {
        this.saveToken(token, key)
    }

    public func testQuiesce(quiesceResponse: MqttException): Unit {
        this.quiesce(quiesceResponse)
    }
}

class MyMqttDeliveryToken <: MqttDeliveryToken  {
    public init(logContext: String) {
        super(logContext)
    }

    public func testSetMessage(msg: MqttMessage): Unit {
        setMessage(msg)
    }
}
