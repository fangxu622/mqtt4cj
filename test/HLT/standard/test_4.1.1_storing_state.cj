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
    let tester = Storingstate()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class Storingstate {
    let className = "SendReceiveTest"
    let serverURI_tcp = "tcp://broker.emqx.io:1883"
    
    @TestCase
    public func testStoringstate(): Unit {
        var methodName: String = "testStoringstate"
        var mqttClient: ?MqttClient = None
        try {
            mqttClient = MqttClient(serverURI_tcp, methodName)
            var mqttClient = mqttClient.getOrThrow()
            var mqttV3Receiver = MqttV3Receiver(mqttClient, false)
            mqttClient.setCallback(mqttV3Receiver)
            var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
            // Clean start: true  - The broker cleans up all client state, including subscriptions, when the client is disconnected.
            // Clean start: false - The broker remembers all client state, including subscriptions, when the client is disconnected.
            //                      Matching publications will get queued in the broker whilst the client is disconnected.
            // For Mqtt V3 cleanSession=false, implies new subscriptions are durable.
            mqttConnectOptions.setCleanSession(false)
            mqttClient.connect(mqttConnectOptions)

            var topicNames: Array<String> = ["testCleanStart_tcp /Topic"]
            var topicQos: Array<Int64> = [0]
            mqttClient.subscribe(topicNames, topicQos)

            var payload: Array<Byte> = ("Message payload " + className + "." + methodName + " First").toArray()
            var mqttTopic: MqttTopic = mqttClient.getTopic(topicNames[0])
            mqttTopic.publish(payload, 1, false)
            var ok = mqttV3Receiver.validateReceipt(topicNames[0], 0, payload)
            if (!ok) {
                throw Exception("Receive failed")
            }

            // Disconnect and reconnect to make sure the subscription and all queued messages are cleared.
            mqttClient.disconnect()
            mqttClient.close()

            // Send a message from another client, to our durable subscription.
            mqttClient = MqttClient(serverURI_tcp, methodName + "Other")
            mqttV3Receiver = MqttV3Receiver(mqttClient, false)
            mqttClient.setCallback(mqttV3Receiver)
            mqttConnectOptions = MqttConnectOptions()
            mqttConnectOptions.setCleanSession(true)
            mqttClient.connect(mqttConnectOptions)
            // Receive the publication so that we can be sure the first client has also received it.
            // Otherwise the first client may reconnect with its clean session before the message has arrived.
            mqttClient.subscribe(topicNames, topicQos)
            payload = ("Message payload " + className + "." + methodName + " Other client").toArray()
            mqttTopic = mqttClient.getTopic(topicNames[0])
            mqttTopic.publish(payload, 1, false)
            ok = mqttV3Receiver.validateReceipt(topicNames[0], 0, payload)
            if (!ok) {
                throw Exception("Receive failed")
            }
            mqttClient.disconnect()
            mqttClient.close()

            // Reconnect and check we have no messages.
            mqttClient = MqttClient(serverURI_tcp, methodName)
            mqttV3Receiver = MqttV3Receiver(mqttClient, false)
            mqttClient.setCallback(mqttV3Receiver)
            mqttConnectOptions = MqttConnectOptions()
            mqttConnectOptions.setCleanSession(true)
            mqttClient.connect(mqttConnectOptions)
            var receivedMessage = mqttV3Receiver.receiveNext(100)
            if (receivedMessage.isSome()) {
                throw Exception("Receive messaqe:" + String.fromUtf8(receivedMessage.getOrThrow().message.getPayload()))
            }

            // Also check that subscription is cancelled.
            payload = ("Message payload " + className + "." + methodName + " Cancelled Subscription").toArray()
            mqttTopic = mqttClient.getTopic(topicNames[0])
            mqttTopic.publish(payload, 1, false)

            receivedMessage = mqttV3Receiver.receiveNext(100)
            if (receivedMessage.isSome()) {
                throw Exception("Receive messaqe:" + String.fromUtf8(receivedMessage.getOrThrow().message.getPayload()))
            }
        } catch (e: Exception) {
            throw e
        } finally {
            try {
                mqttClient.getOrThrow().disconnect()
            } catch (exception: Exception) {
                // do nothing
            }

            try {
                mqttClient.getOrThrow().close()
            } catch (exception: Exception) {
                // do nothing
            }
        }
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
        var waitMilliseconds = 6000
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
