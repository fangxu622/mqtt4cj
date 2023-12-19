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
    let tester = TestClientComms2()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class TestClientComms2 {
    @TestCase
    public func test1(): Unit {
        var flag = true
        var conn = MqttConnectOptions()
        var mp = MemoryPersistence()
        mp.open("", "")
        let comm = ClientComms.build(
            MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
            mp,
            TimerPingSender(),
            SystemHighResolutionTimer()
        )
        try {
            comm.checkForActivity()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test2(): Unit {
        var flag = true
        var conn = MqttConnectOptions()
        var mp = MemoryPersistence()
        mp.open("", "")
        let comm = ClientComms.build(
            MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
            mp,
            TimerPingSender(),
            SystemHighResolutionTimer()
        )
        try {
            comm.setRestingState(true)
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test3(): Unit {
        var flag = true
        var conn = MqttConnectOptions()
        var mp = MemoryPersistence()
        mp.open("", "")
        let comm = ClientComms.build(
            MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
            mp,
            TimerPingSender(),
            SystemHighResolutionTimer()
        )
        try {
            comm.setDisconnectedMessageBuffer(DisconnectedMessageBuffer(DisconnectedBufferOptions()))
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test4(): Unit {
        var flag = false
        var conn = MqttConnectOptions()
        var mp = MemoryPersistence()
        mp.open("", "")
        let comm = ClientComms.build(
            MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
            mp,
            TimerPingSender(),
            SystemHighResolutionTimer()
        )
        try {
            comm.getBufferedMessageCount()
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test5(): Unit {
        var flag = false
        var conn = MqttConnectOptions()
        var mp = MemoryPersistence()
        mp.open("", "")
        let comm = ClientComms.build(
            MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
            mp,
            TimerPingSender(),
            SystemHighResolutionTimer()
        )
        try {
            comm.getBufferedMessage(1)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test6(): Unit {
        var flag = false
        var conn = MqttConnectOptions()
        var mp = MemoryPersistence()
        mp.open("", "")
        let comm = ClientComms.build(
            MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
            mp,
            TimerPingSender(),
            SystemHighResolutionTimer()
        )
        try {
            comm.deleteBufferedMessage(1)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test7(): Unit {
        var flag = true
        var conn = MqttConnectOptions()
        var mp = MemoryPersistence()
        mp.open("", "")
        let comm = ClientComms.build(
            MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
            mp,
            TimerPingSender(),
            SystemHighResolutionTimer()
        )
        try {
            comm.getActualInFlight()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test8(): Unit {
        var flag = true
        var conn = MqttConnectOptions()
        var mp = MemoryPersistence()
        mp.open("", "")
        let comm = ClientComms.build(
            MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
            mp,
            TimerPingSender(),
            SystemHighResolutionTimer()
        )
        try {
            comm.setDisconnectedMessageBuffer(DisconnectedMessageBuffer(DisconnectedBufferOptions()))
            comm.notifyConnect()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }
}
class SystemHighResolutionTimer <: HighResolutionTimer {
    public func duration(): Duration {
        return DateTime.now().toUnixTimeStamp()
    }
}