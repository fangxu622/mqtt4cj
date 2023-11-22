// EXEC: cjc %import-path %L %l %f 
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import time.*
from std import sync.*

main(): Int64 {
    let tester = TokenTester()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class TokenTester {
    @TestCase
    public func test1(): Unit {
        var flag = false
        let mqtttoken = TestToken("cilentid1")
        let fut: Future<Int64> = spawn {
             =>
            mqtttoken.testwaitForResponse()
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
        let mqtttoken = TestToken("cilentid1")
        let res = mqtttoken.testisCompletePending()
        @Assert(res, false) //defaulrt false
    }

    @TestCase
    public func test3(): Unit {
        let mqtttoken = TestToken("cilentid1")
        mqtttoken.setMessage(MqttMessage([0, 2, 1]))
        mqtttoken.testmarkComplete(MqttConnack([1, 1, 1, 1]), None)
        var res = mqtttoken.getMessage()
        @Assert(res.isNone(), true)
    }

    @TestCase
    public func test4(): Unit {
        let mqtttoken = TestToken("cilentid1")
        mqtttoken.setMessage(MqttMessage([0, 2, 1]))
        mqtttoken.testmarkComplete(None, None)
        var res = mqtttoken.getMessage()
        @Assert(res.isSome(), true)
    }

    @TestCase
    public func test5(): Unit {
        var flag = false
        let mqtttoken = TestToken("cilentid1")
        let fut: Future<Bool> = spawn {
            mqtttoken.waitUntilSent()
            return true
        }
        sleep(Duration.second)
        mqtttoken.testnotifyComplete()
        let res: Option<Bool> = fut.get(1000 * 1000 * 2000) //检测到发送完成，成功获取
        match (res) {
            case Some(v) => flag = true
            case None => flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test6(): Unit {
        var flag = false
        let mqtttoken = TestToken("cilentid1")
        let fut: Future<Bool> = spawn {
            mqtttoken.waitUntilSent()
            return true
        }
        sleep(Duration.second)
        let res: Option<Bool> = fut.get(1000 * 1000 * 2000) //未检测到发送完成，阻塞
        match (res) {
            case Some(v) => flag = false
            case None => flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test7(): Unit {
        let mqtttoken = TestToken("cilentid1")
        mqtttoken.testmarkComplete(None, None)
        let res = mqtttoken.testisCompletePending()
        @Assert(res, true) //mark 后为 true
    }

    @TestCase
    public func test8(): Unit {
        let mqtttoken = TestToken("cilentid1")
        mqtttoken.testmarkComplete(None, None)
        mqtttoken.testnotifyComplete()
        let res = mqtttoken.testisCompletePending()
        @Assert(res, false) //mark 后再 notifyComplete 又为 false

    }

    @TestCase
    public func test9(): Unit {
        var flag = false
        let mqtttoken = TestToken("cilentid1")
        let fut: Future<Bool> = spawn {
            mqtttoken.waitUntilSent()
            return true
        }
        sleep(Duration.second)
        mqtttoken.testnotifySent()
        let res: Option<Bool> = fut.get(1000 * 1000 * 2000) //检测到发送完成，成功获取
        match (res) {
            case Some(v) => flag = true
            case None => flag = false
        }
        @Assert(flag, true)

    }
}
public class TestToken <: Token {
    public init(logContext: String) {
        super(logContext)
    }

    public func testwaitForResponse(): ?MqttWireMessage {
        waitForResponse()
    }

    public func testisCompletePending(): Bool {
        isCompletePending()
    }

    public func testmarkComplete(msg: ?MqttWireMessage, ex: ?MqttException): Unit {
        markComplete(msg, ex)
    }

    public func testnotifyComplete(): Unit {
        notifyComplete()
    }

    public func testnotifySent(): Unit {
        notifySent()
    }
}
