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
        var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
        mqttConnectOptions.setCleanSession(false)
        try {
            mqttClient = MqttClient(serverURI_tcp, "Messagereceipt")
            var mqttClient = mqttClient.getOrThrow()
            let topicNames: Array<String> = ["topicPrefix Messagereceipt/Topic"]
            let topicQos: Array<Int64> = [1]
            let payload: Array<Byte> = ("Message payload SendReceiveTest.Messagereceipt").toArray()

            spawn {
                let mqttClient2 = MqttClient(serverURI_tcp, "Messagereceipt3")
                mqttClient2.connect()
                sleep(Duration.second * 1)
                //等待1秒后发布
                var mqttTopic2: MqttTopic = mqttClient2.getTopic(topicNames[0])
                mqttTopic2.publish(payload, 2, false)
                mqttClient2.disconnect()
                mqttClient2.close()
            }

            var mqttV3Receiver: MqttV3Receiver = MqttV3Receiver(mqttClient, false)
            mqttClient.setCallback(mqttV3Receiver)
            mqttClient.connect(mqttConnectOptions)
            mqttClient.subscribe(topicNames, topicQos)

            var mqttTopic: MqttTopic = mqttClient.getTopic(topicNames[0])
            mqttClient.disconnect()
            //断连，等待四秒，中途有消息发布过来
            sleep(Duration.second * 4)
            //重连后接收可接收断连后中途发布过来的订阅消息
            mqttClient.connect(mqttConnectOptions)
            var ok: Bool = mqttV3Receiver.validateReceipt(topicNames[0], 1, payload)
            if (!ok) {
                throw Exception("receive error")
            }
        } catch (e: Exception) {
            @Assert("",e.toString())
        } finally {
            if (mqttClient.isSome()) {
                mqttClient.getOrThrow().disconnect()
                mqttClient.getOrThrow().close()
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
            println("none")
            return false
        }

        if (!(sendTopic == (receivedMessage.getOrThrow().topic))) {
            println("topic")
            return false
        }

        if (sentBytes != receivedMessage.getOrThrow().message.getPayload()) {
            println("byte")
            return false
        }

        if (expectedQos != receivedMessage.getOrThrow().message.getQos()) {
            println("qos")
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
