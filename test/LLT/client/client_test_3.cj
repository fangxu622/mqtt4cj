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
    let tester = TestClient3()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class TestClient3 {
    @TestCase
    public func test1(): Unit {
        var flag = true
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttClient(serverURI, "testRemoteConnect_tcp31")
        try {
            mqttClient.setTimeToWait(Duration.nanosecond)
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test2(): Unit {
        var flag = false
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttClient(serverURI, "testRemoteConnect_tcp31")
        try {
            mqttClient.unsubscribe("testRemoteConnect_tcp31")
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
        let mqttClient = MqttClient(serverURI, "testRemoteConnect_tcp33")
        try {
            mqttClient.publish("testRemoteConnect_tcp31" , Array<Byte>(), 0, false)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test4(): Unit {
        var flag = true
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttClient(serverURI, "testRemoteConnect_tcp34")
        try {
            mqttClient.close()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test5(): Unit {
        var flag = true
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttClient(serverURI, "testRemoteConnect_tcp34")
        try {
            mqttClient.isClosed()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test6(): Unit {
        var flag = true
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttClient(serverURI, "testRemoteConnect_tcp34")
        try {
            mqttClient.close(false)
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test7(): Unit {
        var flag = true
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttClient(serverURI, "testRemoteConnect_tcp34")
        try {
            mqttClient.getClientId()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test8(): Unit {
        var flag = true
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttClient(serverURI, "testRemoteConnect_tcp34")
        try {
            mqttClient.getPendingDeliveryTokens()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test9(): Unit {
        var flag = true
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttClient(serverURI, "testRemoteConnect_tcp34")
        try {
            mqttClient.getServerURI()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test10(): Unit {
        var flag = false
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttClient(serverURI, "testRemoteConnect_tcp34")
        try {
            mqttClient.getCurrentServerURI()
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
        let mqttClient = MqttClient(serverURI, "testRemoteConnect_tcp34")
        try {
            mqttClient.isConnected()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test12(): Unit {
        var flag = true
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttClient(serverURI, "testRemoteConnect_tcp34")
        try {
            mqttClient.isConnecting()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test13(): Unit {
        var flag = true
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttClient(serverURI, "testRemoteConnect_tcp34")
        try {
            mqttClient.setManualAcks(false)
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test14(): Unit {
        var flag = true
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttClient(serverURI, "testRemoteConnect_tcp34")
        try {
            mqttClient.messageArrivedComplete(0,0)
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test15(): Unit {
        var flag = false
        let methodName = "t1"
        let serverURI = "tcp://broker.emqx.io"
        let mqttClient = MqttClient(serverURI, "testRemoteConnect_tcp34")
        try {
            mqttClient.reconnect()
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

}
