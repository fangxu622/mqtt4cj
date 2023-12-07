// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import time.*
from std import collection.*
from std import sync.*
from std import socket.*

// let serverURI = "ws://127.0.0.1:8083/mqtt"
let serverURI = "ws://broker.emqx.io:8083/mqtt"
var topicFilter: String = "id_89_6361091"
let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "")
func info1(str: ToString): Unit {
    log.info("", "", str.toString())
}
func error1(str: ToString): Unit {
    log.error("", "", str.toString())
}
main(): Int64 {
    let tester = Tester()
    tester.t1()
    // tester.t2()
	0
}

@Test
public class Tester {
    @TestCase
    func t1(): Unit {
        let methodName: String = "testVeryLargeMessage"
        var flag = true
        var connectToken: IMqttToken
        var subToken: IMqttToken
        var pubToken: IMqttDeliveryToken
        var disconnectToken: IMqttToken
        var mqttClient: MqttAsyncClient = MqttAsyncClient.build(serverURI, methodName)

        try {
            var mqttV3Receiver = MqttV3Receiver(mqttClient, false)
            mqttClient.setCallback(mqttV3Receiver)
            var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
            var duration = Duration.second * 30
            mqttConnectOptions.setKeepAliveInterval(duration)

            connectToken = mqttClient.connect(mqttConnectOptions, None, None)
            info1("Connecting...(serverURI: ${serverURI}, ClientId:${methodName}, cleanSession: false")
            connectToken.waitForCompletion()

            subToken = mqttClient.subscribe([topicFilter], [0], None, None, None)
            info1("Subscribing to...${topicFilter}")
            subToken.waitForCompletion()

            let largeSize = 20 * (1 << 20)
            let message = Array<Byte>(largeSize, item: b's')
            
            pubToken = mqttClient.publish(topicFilter, message, 2, false, None, None)
            info1("Publishing to...${topicFilter}")
            pubToken.waitForCompletion()

            var ok: Bool = mqttV3Receiver.validateReceipt(topicFilter, 0, message)
            println("ok: ${ok}")
            if (!ok) {
                throw Exception("receive error")
            }

            disconnectToken = mqttClient.disconnect(None, None)
            info1("Disconnecting...")
            disconnectToken.waitForCompletion()

        } catch (e: Exception) {
            flag = false
            error1("Failed:${methodName} exception=${"exception"}")
        } finally {
            @Assert(flag, false)
            info1("Close...111")
            mqttClient.close()
        }
    }
    @TestCase
    func t2(): Unit {
        let methodName: String = "testQoS0Tokens"
        let topicFilter: String = "id_89_6361091"
        let tokenCount: Int64 = 100
        var flag = true
        var connectToken: IMqttToken
        var subToken: IMqttToken
        var disconnectToken: IMqttToken
        let mqttClient: MqttAsyncClient = MqttAsyncClient.build(serverURI, methodName)

        try {
            // var pubTokens: ArrayList<IMqttDeliveryToken> = ArrayList<IMqttDeliveryToken>()
            var mqttV3Receiver = MqttV3Receiver(mqttClient, false)
            mqttClient.setCallback(mqttV3Receiver)
            var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
            mqttConnectOptions.setMaxInflight(tokenCount)

            connectToken = mqttClient.connect(mqttConnectOptions)
            info1("Connecting...(serverURI: ${serverURI}, ClientId:${methodName}, cleanSession: false")
            connectToken.waitForCompletion()

            subToken = mqttClient.subscribe(topicFilter, 2)
            info1("Subscribing to...${topicFilter}")
            subToken.waitForCompletion()

            // for (i in 0..tokenCount) {
            //     var pubToken: IMqttDeliveryToken = mqttClient.publish(topicFilter, b"message", 0, false, None, None)
            //     pubTokens.append(pubToken)
            // }

            let initElement_sub = {
                a: Int64 => return mqttClient.publish(topicFilter, b"message", 0, false, None, None)
            }
            var pubTokens = Array<IMqttDeliveryToken>(tokenCount, initElement_sub)
            sleep(Duration.millisecond * 10000)
            println("pubTokens.size: ${pubTokens.size}")

            info1("${tokenCount} message sent")
            
            var errors = 0
            for (i in 0..tokenCount) {
                try {
                    pubTokens[i].waitForCompletion(Duration.millisecond * 1000)
                } catch (e: Exception) {
                    errors++
                }
            }
            info1("Number of waits incomplete ${errors}")

            println(mqttV3Receiver.receivedMessageCount())
            // while (mqttV3Receiver.receivedMessageCount() < tokenCount) {
            //     sleep(Duration.millisecond * 1000)
            //     println(mqttV3Receiver.receivedMessageCount())
            // }

            println(99)

        } catch (exception: Exception) {
            flag = false
            info1("caught exception:${exception}")
            error1("Failed:${methodName} exception=${exception}")
        } finally {
            @Assert(flag, false)
            info1("Close...")
            disconnectToken = mqttClient.disconnect(None, None)
            info1("Disconnecting...")
            disconnectToken.waitForCompletion()
            mqttClient.close()

        }
    }

}

public class MqttV3Receiver <: MqttCallback {
    let automaticReconnect: Bool
    let client: MqttAsyncClient
    static let className: String = "MqttV3Receiver"
    static let TRACE_GROUP: String = "Test"
    private var reportConnectionLoss = true
    private var connected = false
    private var clientId: String = ""
    private var receivedMessages = ArrayList<ReceivedMessage>()
    private var lock: Monitor = Monitor()

    init(client: MqttAsyncClient, isAutomaticReconnect: Bool) {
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

    public func receivedMessageCount(): Int64{
        return receivedMessages.size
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

        // println("sentBytes.size: ${sentBytes.size}")
        // println("ss.size: ${receivedMessage.getOrThrow().message.getPayload().size}")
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