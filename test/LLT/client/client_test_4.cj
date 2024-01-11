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
    let tester = TestClient4()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class TestClient4 {
    @TestCase
    public func test01(): Unit {
        var methodName: String = "testLargeMessage_tcp"
        var mqttClient: ?MqttAsyncClient = None
        try {
            mqttClient = MqttAsyncClient.build("tcp://broker.emqx.io:1883", "test_getBufferedMessage")
            var mqttClient = mqttClient.getOrThrow()
            mqttClient.connect()

            var largeSize = 10
            var topicNames: Array<String> = ["testLargeMessage /Topic"]
            var topicQos: Array<Int64> = [0]
            var message = Array<Byte>(largeSize, item: 115)
            while (!mqttClient.isConnected()) {}
            mqttClient.getBufferedMessage(0)
        } catch (exception: Exception) {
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

    @TestCase
    public func test02(): Unit {
        var mqttClient: ?MqttAsyncClient = None
        try {
            mqttClient = MqttAsyncClient.build("tcp://broker.emqx.io:1883", "test_reconnect")
            var mqttClient = mqttClient.getOrThrow()
            var con = MqttConnectOptions()
            con.setAutomaticReconnect(true)
            mqttClient.connect()
            mqttClient.disconnect()

            var largeSize = 10
            var topicNames: Array<String> = ["testLargeMessage /Topic"]
            var topicQos: Array<Int64> = [0]
            var message = Array<Byte>(largeSize, item: 115)
            while (!mqttClient.isConnected()) {}
            mqttClient.disconnect()
            mqttClient.getBufferedMessage(0)
        } catch (exception: Exception) {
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

    @TestCase
    public func test03(): Unit {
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
        var a = mqtoken("12")
        a.set(MqttMessage())
        try {
            comm.removeMessage(a)
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test04(): Unit {
        var flag = true
        let arr = ByteArrayStream()
        arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        var conn = BufferedMessage(mqttAck, mqtoken("TEST"))
        try {
            conn.getMessage()
            conn.getToken()
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test05(): Unit {
        var flag = false
        let arr = ByteArrayStream()
        arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        var opt = DisconnectedBufferOptions()
        opt.setBufferSize(1)
        var dmb = DisconnectedMessageBuffer(opt)
        try {
            dmb.putMessage(mqttAck, mqtoken("TEST"))
            dmb.putMessage(mqttAck, mqtoken("TEST1"))
            dmb.putMessage(mqttAck, mqtoken("TEST2"))
        } catch (e: Exception) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test06(): Unit {
        var flag = true
        let arr = ByteArrayStream()
        arr.write(32u8, 4u8, 108u8, 111u8, 118u8, 101u8)
        let bytes = arr.bytes()
        let mqttAck = MqttWireMessage.createWireMessage(bytes)
        var opt = DisconnectedBufferOptions()
        opt.setBufferSize(1)
        opt.setDeleteOldestMessages(true)
        var dmb = DisconnectedMessageBuffer(opt)
        dmb.setMessageDiscardedCallBack(MessageDiscardedCallback())
        try {
            dmb.putMessage(mqttAck, mqtoken("TEST"))
            dmb.putMessage(mqttAck, mqtoken("TEST1"))
            dmb.putMessage(mqttAck, mqtoken("TEST2"))
        } catch (e: Exception) {
            flag = false
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test07(): Unit {
        var lf = LoggerFactory()
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        let out: ByteArrayStream = ByteArrayStream()
        log.setOutput(out)
        log.info("classname", "methodName", "118")
        log.level
        log.all("classname", "methodName", "118", ["415d4"])
        log.all("classname", "methodName", "118", ["415d4"], Exception())
        log.all("classname", "methodName", "118")
        log.off("classname", "methodName", "118", ["415d4"])
        try {
            MqttLogger.mapJULLevel(8)
        } catch (e: Exception) {
            @Assert(String.fromUtf8(out.readToEnd()).contains("<200=internalSend key={0} message={1} token={2}"), true)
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
