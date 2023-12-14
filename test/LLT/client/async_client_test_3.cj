// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import fs.*
from std import io.*
from std import socket.*
from net import tls.*
from std import collection.HashMap
from std import time.{Duration, DateTime}

main(): Int64 {
    let tester = TestAClient3()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class TestAClient3 {
    @TestCase
    public func test1(): Unit {
        var flag = false
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId31")
        try {
            mqttClient.subscribe(["None"], [0], None)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test2(): Unit {
        var flag = false
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId32")
        try {
            mqttClient.subscribe(["None"], [0], None)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test3(): Unit {
        var flag = false
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId33")
        try {
            mqttClient.unsubscribe("None")
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test4(): Unit {
        var flag = false
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId34")
        try {
            mqttClient.unsubscribe(["None"])
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test5(): Unit {
        var flag = false
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId35")
        try {
            mqttClient.publish("None", Array<Byte>(), 0, false)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test6(): Unit {
        var flag = false
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId36")
        try {
            mqttClient.publish("None", MqttMessage(b"asd"))
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test7(): Unit {
        var flag = true
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId37")
        try {
            mqttClient.setBufferOpts(DisconnectedBufferOptions())
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test8(): Unit {
        var flag = false
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId38")
        try {
            mqttClient.getBufferedMessageCount()
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test9(): Unit {
        var flag = false
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId39")
        try {
            mqttClient.getBufferedMessage(0)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test10(): Unit {
        var flag = false
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId310")
        try {
            mqttClient.deleteBufferedMessage(0)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test11(): Unit {
        var flag = true
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId311")
        try {
            mqttClient.getInFlightMessageCount()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }
}
