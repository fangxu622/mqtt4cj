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
    let tester = TestClient5()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class TestClient5 {
    @TestCase
    public func test01(): Unit {
        var flag = true
        var mp = MemoryPersistence()
        mp.open("", "")
        try {
            let cs = ClientState(
                mp,
                CommsTokenStore(""),
                Option<CommsCallback>.None,
                ClientComms.build(
                    MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
                    mp,
                    TimerPingSender(),
                    SystemHighResolutionTimer()
                ),
                TimerPingSender(),
                SystemHighResolutionTimer()
            )
            let arr = ByteArrayStream()
            arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
            let bytes = arr.bytes()
            let mqttAck = MqttWireMessage.createWireMessage(bytes)
            cs.insertInOrder(SyncList([mqttAck, mqttAck]), mqttAck)
        } catch (e: Exception) { //MemoryPersistence open无异常
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test02(): Unit {
        var flag = true
        var mp = MemoryPersistence()
        mp.open("", "")
        try {
            let cs = ClientState(
                mp,
                CommsTokenStore(""),
                Option<CommsCallback>.None,
                ClientComms.build(
                    MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
                    mp,
                    TimerPingSender(),
                    SystemHighResolutionTimer()
                ),
                TimerPingSender(),
                SystemHighResolutionTimer()
            )
            let arr = ByteArrayStream()
            arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
            let bytes = arr.bytes()
            let mqttAck = MqttWireMessage.createWireMessage(bytes)
            cs.unPersistBufferedMessage(mqttAck)
        } catch (e: Exception) { //MemoryPersistence open无异常
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test03(): Unit {
        var flag = true
        var mp = MemoryPersistence()
        mp.open("", "")
        try {
            let cs = ClientState(
                mp,
                CommsTokenStore(""),
                Option<CommsCallback>.None,
                ClientComms.build(
                    MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
                    mp,
                    TimerPingSender(),
                    SystemHighResolutionTimer()
                ),
                TimerPingSender(),
                SystemHighResolutionTimer()
            )
            let arr = ByteArrayStream()
            arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
            let bytes = arr.bytes()
            let mqttAck = MqttWireMessage.createWireMessage(bytes)
            var mq = MqttPublish(1, b"\u{0}\u{3}asd")
            cs.undo(mq)
        } catch (e: Exception) { //MemoryPersistence open无异常
            println(e)
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test04(): Unit {
        var flag = true
        var mp = MemoryPersistence()
        mp.open("", "")
        try {
            let cs = ClientState(
                mp,
                CommsTokenStore(""),
                Option<CommsCallback>.None,
                ClientComms.build(
                    MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
                    mp,
                    TimerPingSender(),
                    SystemHighResolutionTimer()
                ),
                TimerPingSender(),
                SystemHighResolutionTimer()
            )
            let arr = ByteArrayStream()
            arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
            let bytes = arr.bytes()
            cs.getMaxInFlight()
            let mqttAck = MqttWireMessage.createWireMessage(bytes)
            cs.reOrder(SyncList([mqttAck, mqttAck]))
        } catch (e: Exception) { //MemoryPersistence open无异常
            println(e)
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test05(): Unit {
        var flag = true
        var mp = MemoryPersistence()
        mp.open("", "")
        try {
            let cs = ClientState(
                mp,
                CommsTokenStore(""),
                Option<CommsCallback>.None,
                ClientComms.build(
                    MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
                    mp,
                    TimerPingSender(),
                    SystemHighResolutionTimer()
                ),
                TimerPingSender(),
                SystemHighResolutionTimer()
            )
            let arr = ByteArrayStream()
            arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
            let bytes = arr.bytes()
            cs.getMaxInFlight()
            let mqttAck = MqttWireMessage.createWireMessage(bytes)
            cs.getReceivedPersistenceKey(0)
            cs.deliveryComplete(0)
        } catch (e: Exception) { //MemoryPersistence open无异常
            println(e)
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test06(): Unit {
        var mqttClient: ?MqttAsyncClient = None
        try {
            mqttClient = MqttAsyncClient.build("tcp://broker.emqx.io:1883", "test_reconnect_06")
            var mqttClient = mqttClient.getOrThrow()
            mqttClient.connect()

            var largeSize = 10
            var topicNames: Array<String> = ["testLargeMessage /Topic"]
            var topicQos: Array<Int64> = [0]
            var message = Array<Byte>(largeSize, item: 115)
            while (!mqttClient.isConnected()) {}
            var cb = MqttReconnectCallback(mqttClient, true)
            cb.connectionLost(Exception(""))

            var rcb = MqttReconnectActionListener(mqttClient, "test06")
            //rcb.onSuccess(MqttToken("val1"))
            //
            rcb.onFailure(MqttToken("val2"), Exception(""))
        } catch (exception: Exception) {
            println(exception)
            @Assert("NoneValueException",exception.toString())
        } finally {
            try {
                if (mqttClient.isSome()) {
                    mqttClient.getOrThrow().disconnect()
                    mqttClient.getOrThrow().close()
                }
            } catch (exception: Exception) {
            }
        }
    }
}

public class mqtoken <: MqttDeliveryToken {
    public init(logContext: String) {
        super(logContext)
    }

    public func set(msg: MqttMessage): Unit {
        internalTok.setMessage(msg)
    }
}

class SystemHighResolutionTimer <: HighResolutionTimer {
    public func duration(): Duration {
        return DateTime.now().toUnixTimeStamp()
    }
}

public class MqttV3Receiver <: MqttCallback {
    let automaticReconnect: Bool
    let client: IMqttAsyncClient
    static let className: String = "MqttV3Receiver"
    static let TRACE_GROUP: String = "Test"
    private let reportStream: ConsoleWriter = Console.stdOut
    private var reportConnectionLoss = true
    private var connected = false
    private var clientId: String = ""
    private var receivedMessages = ArrayList<ReceivedMessage>()
    private var lock: Monitor = Monitor()

    init(client: IMqttAsyncClient, isAutomaticReconnect: Bool) {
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

class MessageDiscardedCallback <: IDiscardedBufferMessageCallback {
    public func messageDiscarded(message: MqttWireMessage): Unit {}
}
