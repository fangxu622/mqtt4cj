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
    let tester = Messagereceipt()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class Messagereceipt {
    let className = "SendReceiveTest"
    let serverURI_tcp = "tcp://broker.emqx.io:1883"

    @TestCase
    public func test(): Unit {
        var methodName: String = "Messagereceipt"
        var mqttClient: ?MqttClient = None
        try {
            mqttClient = MqttClient(serverURI_tcp, methodName)
            var mqttClient = mqttClient.getOrThrow()
            var mqttV3Receiver = MqttV3Receiver(mqttClient, false)
            mqttClient.setCallback(mqttV3Receiver)

            mqttClient.connect()

            let topicNames: Array<String> = ["Messagereceipt /Topic"]
            let topicQos: Array<Int64> = [1]
            mqttClient.subscribe(topicNames, topicQos)

            let payload: Array<Byte> = ("Message payload " + className + "." + methodName + " First").toArray()
            var mqttTopic: MqttTopic = mqttClient.getTopic(topicNames[0])

            let fut: Future<Bool> = spawn {
                let mqttClient2 = MqttClient(serverURI_tcp, "Messagereceipt2")
                var mqttV3Receiver2 = MqttV3Receiver(mqttClient2, false)
                mqttClient2.setCallback(mqttV3Receiver2)

                mqttClient2.connect()
                mqttClient2.subscribe(topicNames, topicQos)
                var mqttTopic2: MqttTopic = mqttClient2.getTopic(topicNames[0])
                mqttTopic2.publish(payload, 1, false)
                var ok = mqttV3Receiver2.validateReceipt(topicNames[0], 1, payload)
                if (!ok) {
                    return false
                }
                return true
            }

            //check receive from another client
            var ok = mqttV3Receiver.validateReceipt(topicNames[0], 1, payload)
            if (!ok) {
                throw Exception("Receive failed1")
            }
            let res: Option<Bool> = fut.get(1000 * 1000 * 1000 * 1000)
            match (res) {
                case Some(v) => if (!v) {
                    throw Exception("Receive failed2")
                }
                case None => throw Exception("Receive failed3")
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
            println("None")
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
