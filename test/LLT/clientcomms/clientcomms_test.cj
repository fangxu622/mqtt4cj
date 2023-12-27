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
    let tester = TestClientComms()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class TestClientComms {
    @TestCase
    public func test01(): Unit {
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
        let arr = ByteArrayStream()
        arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        try {
            comm.sendNoWait(mqttAck, MqttToken("12"))
        } catch (e: Exception) {
            flag = true
        }

        @Assert(flag, true)
    }

    @TestCase
    public func test02(): Unit {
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
        let arr = ByteArrayStream()
        arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        comm.setDisconnectedMessageBuffer(DisconnectedMessageBuffer(DisconnectedBufferOptions()))
        try {
            comm.sendNoWait(mqttAck, MqttToken("12"))
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test03(): Unit {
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
            comm.removeMessage(MqttDeliveryToken("12"))
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test04(): Unit {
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
            comm.disconnectForcibly(Duration.nanosecond, Duration.nanosecond)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, false)
    }

    @TestCase
    public func test05(): Unit {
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
        flag = !comm.isResting()
        @Assert(flag, true)
    }

    @TestCase
    public func test06(): Unit {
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
            comm.setManualAcks(true)
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test07(): Unit {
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
            comm.messageArrivedComplete(1,0)
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test08(): Unit {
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
            comm.getPendingDeliveryTokens()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test09(): Unit {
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
            comm.getConOptions()
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test10(): Unit {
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
            comm.getDebug()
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