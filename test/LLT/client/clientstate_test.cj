// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import fs.*
from std import io.*
from std import socket.*
from net import tls.*
from std import collection.*
from std import sync.*
from std import time.{Duration, DateTime}
from std import console.*

main(): Int64 {
    let tester = TestClientstate()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class TestClientstate {
    let serverURI_tcp = "tcp://broker.emqx.io:1883"
    
    @TestCase
    public func test1(): Unit {
        var flag = false
        var conn = MqttConnectOptions()
        var mp = MemoryPersistence()
        mp.open("", "")
        let mqttPublish = MqttPublish(1, b"\u{0}\u{3}asd")
        mp.put("r-sads", mqttPublish)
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
    public func test2(): Unit {
        var flag = false
        var conn = MqttConnectOptions()
        var mp = MemoryPersistence()
        mp.open("", "")
        let mqttPublish = MqttPublish(1, b"\u{0}\u{3}asd")
        mp.put("s-sads", mqttPublish)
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
    public func test3(): Unit {
        var flag = false
        var conn = MqttConnectOptions()
        var mp = MemoryPersistence()
        mp.open("", "")
        try {
            let mqttPublish = MqttPublish(1, b"\u{0}\u{3}asd")
            mp.put("s-sads", testpre())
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
            comm.sendNoWait(mqttAck, MqttToken("12"))
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test4(): Unit {
        var flag = false
        var conn = MqttConnectOptions()
        var mp = MemoryPersistence()
        mp.open("", "")
        let mqttPublish = MqttPublish(1, b"\u{0}\u{3}as111d")
        mp.put("sb--saddas", testpre())
        try {
            let comm = ClientComms.build(
                MqttAsyncClient.build("tcp://broker.emqx.io", ""),
                mp,
                TimerPingSender(),
                SystemHighResolutionTimer()
            )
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
        let mqttPublish = MqttPublish(1, b"\u{0}\u{3}as111d")
        mp.put("s--saddas", mqttPublish)
        try {
            let comm = ClientComms.build(
                MqttAsyncClient.build("tcp://broker.emqx.io", ""),
                mp,
                TimerPingSender(),
                SystemHighResolutionTimer()
            )
            let tokenSub: MqttToken = MqttToken("id3")
            let topicFilters = ["testtopic/#"]
            let qos = [1]
            tokenSub.internalTok.setTopics(topicFilters)
            let register: MqttSubscribe = MqttSubscribe(topicFilters, qos)
            let aStream = ByteArrayStream()
            let aArrays = [
                0u8,
                4u8,
                108u8,
                111u8,
                118u8,
                101u8,
                108u8,
                111u8,
                118u8,
                101u8,
                0u8,
                4u8,
                108u8,
                111u8,
                118u8,
                101u8
            ]
            aStream.write(aArrays)
            let sArray = aStream.bytes()
            let mqttConnect = MqttConnect(sArray)
            var dmb = DisconnectedMessageBuffer(DisconnectedBufferOptions())
            let arr = ByteArrayStream()
            arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
            let bytes = arr.bytes()
            let mqttAck = MqttWireMessage.createWireMessage(bytes)
            var tok = MqttToken("tok1")
            dmb.putMessage(mqttAck, tok)
            comm.setDisconnectedMessageBuffer(dmb)

            comm.sendNoWait(mqttConnect, tokenSub)
        } catch (e: Exception) {
            flag = true
        }
    }

    @TestCase
    public func test6(): Unit {
        var flag = false
        var conn = MqttConnectOptions()
        var mp = MemoryPersistence()
        mp.open("", "")
        let mqttPublish = MqttPublish(1, b"\u{0}\u{3}as111d")
        mp.put("s--saddas", mqttPublish)
        try {
            let comm = ClientComms.build(
                MqttAsyncClient.build("tcp://broker.emqx.io", ""),
                mp,
                TimerPingSender(),
                SystemHighResolutionTimer()
            )
            var dco = DisconnectedBufferOptions()
            dco.setPersistBuffer(true)
            var dmb = DisconnectedMessageBuffer(dco)
            let arr = ByteArrayStream()
            arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
            let bytes = arr.bytes()
            let mqttAck = MqttWireMessage.createWireMessage(bytes)
            var tok = MqttToken("tok1")
            dmb.putMessage(mqttAck, tok)
            comm.setDisconnectedMessageBuffer(dmb)

            comm.sendNoWait(mqttAck, tok)
        } catch (e: Exception) {
            flag = true
        }
    }

    @TestCase
    public func test7(): Unit {
        var mqttClient: ?MqttClient = None
        try {
            mqttClient = MqttClient(serverURI_tcp, "testRemoteConnect_tcp")
            var mqttClient = mqttClient.getOrThrow()
            mqttClient.connect()
            mqttClient.disconnect()

            var mqttV3Receiver: MqttV3Receiver = MqttV3Receiver(mqttClient, false)
            mqttClient.setCallback(mqttV3Receiver)
            var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
            mqttConnectOptions.setCleanSession(false)
            mqttClient.connect(mqttConnectOptions)
            var topicNames: Array<String> = ["topicPrefix testRemoteConnect/Topic"]
            var topicQos: Array<Int64> = [0]
            mqttClient.subscribe(topicNames, topicQos)
            var payload: Array<Byte> = ("Message payload SendReceiveTest.testRemoteConnect").toArray()
            var mqttTopic: MqttTopic = mqttClient.getTopic(topicNames[0])
            mqttTopic.publish(payload, 2, false)
            var ok: Bool = mqttV3Receiver.validateReceipt(topicNames[0], 0, payload)
            if (!ok) {
                throw Exception("receive error")
            }
            mqttClient.disconnect()
        } catch (e: Exception) {
            @Assert("",e.toString())
        } finally {
            if (mqttClient.isSome()) {
                mqttClient.getOrThrow().close()
            }
        }
    }
}

public class testpre <: MqttPersistable {
    public func getHeaderBytes(): Array<UInt8> {
        return [1]
    }

    public func getHeaderLength(): Int64 {
        return 1
    }

    public func getHeaderOffset(): Int64 {
        return 0
    }

    public func getPayloadBytes(): Array<UInt8> {
        return [1]
    }

    public func getPayloadLength(): Int64 {
        return 1
    }

    public func getPayloadOffset(): Int64 {
        return 1
    }
}

public class MqttV3Receiver <: MqttCallback {
    let automaticReconnect: Bool
    let client: IMqttClient
    static let className: String = "MqttV3Receiver"
    static let TRACE_GROUP: String = "Test"
    private let reportStream: ConsoleWriter = Console.stdOut
    private var reportConnectionLoss = true
    private var connected = false
    private var clientId: String = ""
    private var receivedMessages = ArrayList<ReceivedMessage>()
    private var lock: Monitor = Monitor()

    init(client: IMqttClient, isAutomaticReconnect: Bool) {
        this.automaticReconnect = isAutomaticReconnect
        this.client = client
    }

    public func connectionLost(_: Exception): Unit {
    }

    public func messageArrived(topic: String, message: MqttMessage): Unit {
        synchronized(lock) {
            var methodName = "messageArrived"
            receivedMessages.append(ReceivedMessage(topic, message))
            lock.notifyAll()
        }
    }

    public func deliveryComplete(_: IMqttDeliveryToken): Unit {
    }

    public func connectComplete(_: Bool, _: String): Unit {
    }

    public func validateReceipt(sendTopic: String, expectedQos: Int64, sentBytes: Array<Byte>): Bool {
        var methodName: String = "validateReceipt"
        var waitMilliseconds = 60000
        var receivedMessage = receiveNext(waitMilliseconds)
        if (receivedMessage.isNone()) {
            return false
        }

        if (!(sendTopic == (receivedMessage.getOrThrow().topic))) {
            return false
        }

        if (sentBytes != receivedMessage.getOrThrow().message.getPayload()) {
            return false
        }

        if (expectedQos != receivedMessage.getOrThrow().message.getQos()) {
            return false
        }
        return true
    }

    public func receiveNext(waitMilliseconds: Int64): ?ReceivedMessage {
        synchronized(lock) {
            var methodName = "receiveNext"

            var receivedMessage: ?ReceivedMessage = None
            if (receivedMessages.isEmpty()) {
                lock.wait(timeout: Duration.millisecond * waitMilliseconds)
            }
            if (!receivedMessages.isEmpty()) {
                receivedMessage = receivedMessages.remove(0)
            }

            return receivedMessage
        }
    }
}

public class ReceivedMessage {
    public var topic: String
    public var message: MqttMessage

    public init(topic: String, message: MqttMessage) {
        this.topic = topic
        this.message = message
    }
}
class SystemHighResolutionTimer <: HighResolutionTimer {
    public func duration(): Duration {
        return DateTime.now().toUnixTimeStamp()
    }
}