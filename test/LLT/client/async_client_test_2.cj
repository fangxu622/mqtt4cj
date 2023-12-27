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
    let tester = TestAClient()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class TestAClient {
    @TestCase
    public func test01(): Unit {
        var flag = false
        let mem = MemoryPersistence()
        mem.open("clientId", "serverURI")
        let methodName = "t1"
        let serverURI = "ws://broker.emqx.io:8083/mqtt"
        let mqttClient = MqttAsyncClient.build(serverURI, "clientId")
        try {
            mqttClient.connect(MqttConnectOptions())
            mqttClient.disconnect()
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test02(): Unit {
        var flag = false
        let mem = MemoryPersistence()
        mem.open("clientId", "serverURI")
        let methodName = "t1"
        let serverURI = "ws://broker.emqx.io:8083/mqtt"
        let mqttClient = MqttAsyncClient.build(serverURI, "clientId2")
        try {
            mqttClient.connect(MqttConnectOptions())
            mqttClient.disconnect(Duration.nanosecond)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test03(): Unit {
        var flag = true
        let mem = MemoryPersistence()
        mem.open("clientId", "serverURI")
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io:1883"
        let mqttClient = MqttAsyncClient.build(serverURI, "clientId3")
        try {
            mqttClient.connect(MqttConnectOptions())
            mqttClient.disconnectForcibly()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test04(): Unit {
        var flag = false
        let serverURI = "ws://broker.emqx.io:8083/mqtt"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId5")
        try {
            mqttClient.connect(MqttConnectOptions())
            mqttClient.disconnectForcibly(Duration.nanosecond,Duration.nanosecond,false)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, false)
    }

    @TestCase
    public func test05(): Unit {
        var flag = false
        let mem = MemoryPersistence()
        mem.open("clientId", "serverURI")
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId4")
        try {
            mqttClient.connect(MqttConnectOptions())
            mqttClient.disconnect()
            flag = mqttClient.isConnecting()
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test06(): Unit {
        var flag = true
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId06")
        try {
            mqttClient.checkPing(None,MyActionListener())
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test07(): Unit {
        var flag = false
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId07")
        try {
            mqttClient.subscribe("None",0,None,None)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test08(): Unit {
        var flag = false
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId08")
        try {
            mqttClient.subscribe("None",0)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test09(): Unit {
        var flag = false
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId09")
        try {
            mqttClient.subscribe(["None"],[0])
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
        let mqttClient = MqttAsyncClient.build(serverURI, "aclientId10")
        try {
            mqttClient.subscribe("None",0, None)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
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
