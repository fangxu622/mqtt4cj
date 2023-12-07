// EXEC: cjc %import-path %L %l %f 
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import time.*
from std import collection.*
from std import io.*
from std import math.*
from std import sync.*
from std import socket.*
from std import console.*

main(): Int64 {
    let tester = disconnected_message_buffer_test()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class disconnected_message_buffer_test {
    @TestCase
    public func test_1(): Unit {
        var flag = false
        var dmb = DisconnectedMessageBuffer(DisconnectedBufferOptions())

        let arr = ByteArrayStream()
        arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        try {
            dmb.putMessage(mqttAck, None)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test_2(): Unit {
        var flag = true
        var dmb = DisconnectedMessageBuffer(DisconnectedBufferOptions())

        let arr = ByteArrayStream()
        arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        var tok = MqttToken("tok1")
        try {
            dmb.putMessage(mqttAck, tok)
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test_3(): Unit {
        var flag = false
        var dmb = DisconnectedMessageBuffer(DisconnectedBufferOptions())

        let arr = ByteArrayStream()
        arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        var tok = MqttToken("tok1")
        try {
            dmb.getMessage(1)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test_4(): Unit {
        var flag = false
        var dmb = DisconnectedMessageBuffer(DisconnectedBufferOptions())

        let arr = ByteArrayStream()
        arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        var tok = MqttToken("tok1")
        try {
            dmb.deleteMessage(1)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test_5(): Unit {
        var flag = false
        var dmb = DisconnectedMessageBuffer(DisconnectedBufferOptions())

        let arr = ByteArrayStream()
        arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        var tok = MqttToken("tok1")
        var num = dmb.getMessageCount()
        @Assert(num, 0)
    }

    @TestCase
    public func test_6(): Unit {
        var flag = true
        var dmb = DisconnectedMessageBuffer(DisconnectedBufferOptions())

        let arr = ByteArrayStream()
        arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        var tok = MqttToken("tok1")
        dmb.setPublishCallback(ReconnectDisconnectedBufferCallback(""))
        @Assert(flag, true)
    }

    @TestCase
    public func test_7(): Unit {
        var flag = true
        var dmb = DisconnectedMessageBuffer(DisconnectedBufferOptions())

        let arr = ByteArrayStream()
        arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        var tok = MqttToken("tok1")
        flag = dmb.isPersistBuffer()
        @Assert(flag, false)
    }

    @TestCase
    public func test_8(): Unit {
        var flag = true
        var dmb = DisconnectedMessageBuffer(DisconnectedBufferOptions())
        let arr = ByteArrayStream()
        arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        var tok = MqttToken("tok1")
        dmb.setMessageDiscardedCallBack(MessageDiscardedCallback())
        @Assert(flag, true)
    }

    @TestCase
    public func test_9(): Unit {
        var dbo = DisconnectedBufferOptions()
        var num = dbo.getBufferSize()
        @Assert(num, 5000)
    }

    @TestCase
    public func test_10(): Unit {
        var flag = false
        var dbo = DisconnectedBufferOptions()
        try {
            var num = dbo.setBufferSize(-1)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test_11(): Unit {
        var flag = false
        var dbo = DisconnectedBufferOptions()
        try {
            var num = dbo.setBufferSize(1)
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, false)
    }

    @TestCase
    public func test_12(): Unit {
        var flag = false
        var dbo = DisconnectedBufferOptions()
        flag = dbo.isBufferEnabled()
        @Assert(flag, false)
    }

    @TestCase
    public func test_13(): Unit {
        var flag = false
        var dbo = DisconnectedBufferOptions()
        dbo.setBufferEnabled(true)
        flag = dbo.isBufferEnabled()
        @Assert(flag, true)
    }

    @TestCase
    public func test_14(): Unit {
        var flag = false
        var dbo = DisconnectedBufferOptions()
        flag = dbo.isPersistBuffer()
        @Assert(flag, false)
    }

    @TestCase
    public func test_15(): Unit {
        var flag = false
        var dbo = DisconnectedBufferOptions()
        dbo.setBufferEnabled(true)
        flag = dbo.isPersistBuffer()
        @Assert(flag, false)
    }

    @TestCase
    public func test_16(): Unit {
        var flag = false
        var dbo = DisconnectedBufferOptions()
        dbo.setPersistBuffer(true)
        flag = dbo.isPersistBuffer()
        @Assert(flag, true)
    }

    @TestCase
    public func test_17(): Unit {
        var flag = false
        var dbo = DisconnectedBufferOptions()
        flag = dbo.isDeleteOldestMessages()
        @Assert(flag, false)
    }

    @TestCase
    public func test_18(): Unit {
        var flag = false
        var dbo = DisconnectedBufferOptions()
        dbo.setDeleteOldestMessages(true)
        flag = dbo.isDeleteOldestMessages()
        @Assert(flag, true)
    }
}

class ReconnectDisconnectedBufferCallback <: IDisconnectedBufferCallback {
    let methodName: String
    public init(methodName: String) {
        this.methodName = methodName
    }

    public func publishBufferedMessage(bufferedMessage: BufferedMessage): Unit {
        throw ExceptionHelper.createMqttException(MqttException.REASON_CODE_CLIENT_NOT_CONNECTED)
    }
}

class MessageDiscardedCallback <: IDiscardedBufferMessageCallback {
    public func messageDiscarded(message: MqttWireMessage): Unit {}
}
