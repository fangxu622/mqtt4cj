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
    let tester = TestPingsender()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class TestPingsender {
    @TestCase
    public func test01(): Unit {
        var flag = true
        var mp = MemoryPersistence()
        mp.open("", "")
        let comm = ClientComms.build(
            MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
            mp,
            TimerPingSender(),
            SystemHighResolutionTimer()
        )
        let ping = TimerPingSender()
        try {
            ping.initialize(comm)
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test02(): Unit {
        var flag = true
        var mp = MemoryPersistence()
        mp.open("", "")
        let comm = ClientComms.build(
            MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
            mp,
            TimerPingSender(),
            SystemHighResolutionTimer()
        )
        let ping = TimerPingSender()
        try {
            ping.initialize(comm)
            ping.start()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test03(): Unit {
        var flag = true
        var mp = MemoryPersistence()
        mp.open("", "")
        let comm = ClientComms.build(
            MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
            mp,
            TimerPingSender(),
            SystemHighResolutionTimer()
        )
        let ping = TimerPingSender()
        try {
            ping.initialize(comm)
            ping.stop()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test04(): Unit {
        var flag = true
        var mp = MemoryPersistence()
        mp.open("", "")
        let comm = ClientComms.build(
            MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
            mp,
            TimerPingSender(),
            SystemHighResolutionTimer()
        )
        let ping = TimerPingSender()
        try {
            ping.initialize(comm)
            ping.schedule(Duration.nanosecond)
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