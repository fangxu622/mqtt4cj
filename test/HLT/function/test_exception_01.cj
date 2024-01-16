// 3rd_party_lib:mqtt4cj/build/mqtt4cj
// 3rd_party_lib_ohos:mqtt4cj/build/aarch64-linux-ohos/release/mqtt4cj
from mqtt4cj import mqttv3.*
from std import fs.*
from std import io.*
from std import socket.*
from net import tls.*
from std import collection.HashMap
from std import time.{Duration, DateTime}

@Test
public class TestException {
    @TestCase
    public func test01(): Unit {
        var ex = MqttException(12, IllegalArgumentException("error test"))
        var res = ex.getReasonCode()
        @Assert(res, 12)
    }

    @TestCase
    public func test02(): Unit {
        var ex = MqttException(1, IllegalArgumentException("error test"))
        var res = ex.getReasonCode()
        @Assert(res, 1)
    }

    @TestCase
    public func test03(): Unit {
        var ex = MqttException(1)
        var res = ex.getCause()
        @Assert(res.isNone(), true) //None
    }

    @TestCase
    public func test04(): Unit {
        var ex = MqttException(1, IllegalArgumentException("error test"))
        var res = ex.getCause().getOrThrow()
        @Assert(res is IllegalArgumentException, true)
    }

    @TestCase
    public func test05(): Unit {
        var ex = MqttPersistenceException(IllegalArgumentException("error test"))
        var res = ex.getReasonCode()
        @Assert(res, 0)
    }

    @TestCase
    public func test06(): Unit {
        var ex = MqttPersistenceException(99, IllegalArgumentException("error test"))
        var res = ex.getReasonCode()
        @Assert(res, 99)
    }

    @TestCase
    public func test07(): Unit {
        var ex = MqttSecurityException(IllegalArgumentException("error test"))
        var res = ex.getReasonCode()
        @Assert(res, 0)
    }

    @TestCase
    public func test08(): Unit {
        var ex = MqttSecurityException(99, IllegalArgumentException("error test"))
        var res = ex.getReasonCode()
        @Assert(res, 99)
    }

    @TestCase
    public func test09(): Unit {
        var ex = MqttSecurityException(64)
        var res = ex.getReasonCode()
        @Assert(res, 64)
    }

    @TestCase
    public func test11(): Unit {
        var ex = ExceptionHelper.createMqttException(0x04)
        @Assert(ex is MqttSecurityException, true)
        var ex2 = ExceptionHelper.createMqttException(0x05)
        @Assert(ex2 is MqttSecurityException, true)
    }

    @TestCase
    public func test12(): Unit {
        var ex = ExceptionHelper.createMqttException(0x55)
        @Assert(ex is MqttException, true)
    }

    @TestCase
    public func test13(): Unit {
        var ex = ExceptionHelper.createMqttException(IllegalArgumentException("error test"))
        @Assert(ex.toString(), "MqttException (0) - IllegalArgumentException: error test")
    }
}
