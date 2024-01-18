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
    let tester = SendReceiveTest()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class SendReceiveTest {
    let className = "SendReceiveTest_ws"
    let serverURI_ws = "ws://127.0.0.1:8083"
    
    let serverURI_wss = "wss://127.0.0.1:8084"
    let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "SendReceiveTest_ws")

    func info1(str: ToString): Unit {
        log.info("SendReceiveTest", "", str.toString())
    }
    func error(str: ToString): Unit {
        log.error("SendReceiveTest", "", str.toString())
    }

    @TestCase
    public func testConnect_ws(): Unit {
        var mqttClient: ?MqttClient = None
        try {
            mqttClient = MqttClient(serverURI_ws, "testConnect_ws")
            var mqttClient = mqttClient.getOrThrow()
            info1("Connecting...(serverURI:${serverURI_ws}, ClientId:testConnect")
            mqttClient.connect()
            info1("Disconnecting...")
            mqttClient.disconnect()
            info1("Connecting...(serverURI:${serverURI_ws}, ClientId:testConnect")
            mqttClient.connect()
            info1("Disconnecting...")
            mqttClient.disconnect()
        } catch (e: Exception) {
            @Assert("",e.toString())
        } finally {
            if (mqttClient.isSome()) {
                info1("Close...")
                mqttClient.getOrThrow().close()
            }
        }
    }

    @TestCase
    public func testConnect_wss(): Unit {
        var mqttClient: ?MqttClient = None
        try {
            mqttClient = MqttClient(serverURI_wss, "testConnect_ws")
            var mqttClient = mqttClient.getOrThrow()
            info1("Connecting...(serverURI:${serverURI_wss}, ClientId:testConnect")
            mqttClient.connect()
            info1("Disconnecting...")
            mqttClient.disconnect()
            info1("Connecting...(serverURI:${serverURI_wss}, ClientId:testConnect")
            mqttClient.connect()
            info1("Disconnecting...")
            mqttClient.disconnect()
        } catch (e: Exception) {
            @Assert("",e.toString())
        } finally {
            if (mqttClient.isSome()) {
                info1("Close...")
                mqttClient.getOrThrow().close()
            }
        }
    }

    @TestCase
    public func testRemoteConnect_ws(): Unit {
        var mqttClient: ?MqttClient = None
        try {
            mqttClient = MqttClient(serverURI_ws, "testRemoteConnect_ws")
            var mqttClient = mqttClient.getOrThrow()
            info1("Connecting...(serverURI:${serverURI_ws}, ClientId:testRemoteConnect")
            mqttClient.connect()
            info1("Disconnecting...")
            mqttClient.disconnect()

            var mqttV3Receiver: MqttV3Receiver = MqttV3Receiver(mqttClient, false)
            info1("Assigning callback...")
            mqttClient.setCallback(mqttV3Receiver)
            var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
            mqttConnectOptions.setCleanSession(false)
            info1("Connecting...(serverURI:${serverURI_ws} ClientId:client1 cleanSession: false")
            mqttClient.connect(mqttConnectOptions)
            var topicNames: Array<String> = ["topicPrefix testRemoteConnect/Topic"]
            var topicQos: Array<Int64> = [0]
            mqttClient.subscribe(topicNames, topicQos)
            info1("subscribe to..." + topicNames[0])
            var payload: Array<Byte> = ("Message payload SendReceiveTest.testRemoteConnect").toArray()
            var mqttTopic: MqttTopic = mqttClient.getTopic(topicNames[0])
            info1("Publishing to..." + topicNames[0])
            mqttTopic.publish(payload, 2, false)
            var ok: Bool = mqttV3Receiver.validateReceipt(topicNames[0], 0, payload)
            if (!ok) {
                throw Exception("receive error")
            }
            info1("Disconnecting...")
            mqttClient.disconnect()
        } catch (e: Exception) {
            @Assert("",e.toString())
        } finally {
            if (mqttClient.isSome()) {
                info1("Close...")
                mqttClient.getOrThrow().close()
            }
        }
    }

    @TestCase
    public func testRemoteConnect_wss(): Unit {
        var mqttClient: ?MqttClient = None
        try {
            mqttClient = MqttClient(serverURI_wss, "testRemoteConnect_ws")
            var mqttClient = mqttClient.getOrThrow()
            info1("Connecting...(serverURI:${serverURI_wss}, ClientId:testRemoteConnect")
            mqttClient.connect()
            info1("Disconnecting...")
            mqttClient.disconnect()

            var mqttV3Receiver: MqttV3Receiver = MqttV3Receiver(mqttClient, false)
            info1("Assigning callback...")
            mqttClient.setCallback(mqttV3Receiver)
            var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
            mqttConnectOptions.setCleanSession(false)
            info1("Connecting...(serverURI:${serverURI_wss} ClientId:client1 cleanSession: false")
            mqttClient.connect(mqttConnectOptions)
            var topicNames: Array<String> = ["topicPrefix testRemoteConnect/Topic"]
            var topicQos: Array<Int64> = [0]
            mqttClient.subscribe(topicNames, topicQos)
            info1("subscribe to..." + topicNames[0])
            var payload: Array<Byte> = ("Message payload SendReceiveTest.testRemoteConnect").toArray()
            var mqttTopic: MqttTopic = mqttClient.getTopic(topicNames[0])
            info1("Publishing to..." + topicNames[0])
            mqttTopic.publish(payload, 2, false)
            var ok: Bool = mqttV3Receiver.validateReceipt(topicNames[0], 0, payload)
            if (!ok) {
                throw Exception("receive error")
            }
            info1("Disconnecting...")
            mqttClient.disconnect()
        } catch (e: Exception) {
            @Assert("",e.toString())
        } finally {
            if (mqttClient.isSome()) {
                info1("Close...")
                mqttClient.getOrThrow().close()
            }
        }
    }

    @TestCase
    public func testLargeMessage_ws(): Unit {
        var methodName: String = "testLargeMessage_ws"
        var mqttClient: ?MqttClient = None
        try {
            mqttClient = MqttClient(serverURI_ws, methodName)
            var mqttClient = mqttClient.getOrThrow()
            var mqttV3Receiver: MqttV3Receiver = MqttV3Receiver(mqttClient, false)
            mqttClient.setCallback(mqttV3Receiver)
            mqttClient.connect()

            var largeSize = 10000
            var topicNames: Array<String> = ["testLargeMessage /Topic"]
            var topicQos: Array<Int64> = [0]
            var message = Array<Byte>(largeSize, item: 115)

            mqttClient.subscribe(topicNames, topicQos)
            mqttClient.unsubscribe(topicNames)
            mqttClient.subscribe(topicNames, topicQos)
            var mqttTopic = mqttClient.getTopic(topicNames[0])
            mqttTopic.publish(message, 0, false)

            var ok = mqttV3Receiver.validateReceipt(topicNames[0], 0, message)
            if (!ok) {
                throw Exception("receive error")
            }
        } catch (exception: Exception) {
            @Assert("",exception.toString())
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
    public func testLargeMessage_wss(): Unit {
        var methodName: String = "testLargeMessage_wss"
        var mqttClient: ?MqttClient = None
        try {
            mqttClient = MqttClient(serverURI_wss, methodName)
            var mqttClient = mqttClient.getOrThrow()
            var mqttV3Receiver: MqttV3Receiver = MqttV3Receiver(mqttClient, false)
            mqttClient.setCallback(mqttV3Receiver)
            mqttClient.connect()

            var largeSize = 10000
            var topicNames: Array<String> = ["testLargeMessage /Topic"]
            var topicQos: Array<Int64> = [0]
            var message = Array<Byte>(largeSize, item: 115)

            mqttClient.subscribe(topicNames, topicQos)
            mqttClient.unsubscribe(topicNames)
            mqttClient.subscribe(topicNames, topicQos)
            var mqttTopic = mqttClient.getTopic(topicNames[0])
            mqttTopic.publish(message, 0, false)

            var ok = mqttV3Receiver.validateReceipt(topicNames[0], 0, message)
            if (!ok) {
                throw Exception("receive error")
            }
        } catch (exception: Exception) {
            @Assert("",exception.toString())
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
    public func testQoSPreserved_ws(): Unit {
        var methodName: String = "testQoSPreserved_ws"
        var mqttClient: ?MqttClient = None
        try {
            mqttClient = MqttClient(serverURI_ws, methodName)
            var mqttClient = mqttClient.getOrThrow()
            var mqttV3Receiver = MqttV3Receiver(mqttClient, false)
            mqttClient.setCallback(mqttV3Receiver)
            mqttClient.connect()

            var topicNames: Array<String> = [
                "testQoSPreserved_ws/Topic0",
                "testQoSPreserved_ws/Topic1",
                "testQoSPreserved_ws/Topic2"
            ]
            var topicQos: Array<Int64> = [0, 1, 2]

            mqttClient.subscribe(topicNames, topicQos)

            var i = 0
            while (i < topicNames.size) {
                var message = ("Message payload " + className + "." + methodName + " " + topicNames[i]).toArray()
                var mqttTopic = mqttClient.getTopic(topicNames[i])
                var iQos = 0
                while (iQos < 3) {
                    info1("Publishing to..." + topicNames[i] + " at Qos ${iQos}")
                    mqttTopic.publish(message, iQos, false)
                    var ok = mqttV3Receiver.validateReceipt(topicNames[i], math.min(iQos, topicQos[i]), message)
                    if (!ok) {
                        throw Exception("Receive failed sub Qos=${topicQos[i]}" + " PublishQos=${iQos}")
                    }
                    iQos++
                }
                i++
            }
        } catch (e: Exception) {
            e.printStackTrace()
            @Assert("", e.toString())
        } finally {
            if (mqttClient.isSome()) {
                info1("Disconnecting...")
                mqttClient.getOrThrow().disconnect()
                info1("Close...")
                mqttClient.getOrThrow().close()
            }
        }
    }

    @TestCase
    public func testQoSPreserved_wss(): Unit {
        var methodName: String = "testQoSPreserved_wss"
        var mqttClient: ?MqttClient = None
        try {
            mqttClient = MqttClient(serverURI_wss, methodName)
            var mqttClient = mqttClient.getOrThrow()
            var mqttV3Receiver = MqttV3Receiver(mqttClient, false)
            mqttClient.setCallback(mqttV3Receiver)
            mqttClient.connect()

            var topicNames: Array<String> = [
                "testQoSPreserved_ws/Topic0",
                "testQoSPreserved_ws/Topic1",
                "testQoSPreserved_ws/Topic2"
            ]
            var topicQos: Array<Int64> = [0, 1, 2]

            mqttClient.subscribe(topicNames, topicQos)

            var i = 0
            while (i < topicNames.size) {
                var message = ("Message payload " + className + "." + methodName + " " + topicNames[i]).toArray()
                var mqttTopic = mqttClient.getTopic(topicNames[i])
                var iQos = 0
                while (iQos < 3) {
                    info1("Publishing to..." + topicNames[i] + " at Qos ${iQos}")
                    mqttTopic.publish(message, iQos, false)
                    var ok = mqttV3Receiver.validateReceipt(topicNames[i], math.min(iQos, topicQos[i]), message)
                    if (!ok) {
                        throw Exception("Receive failed sub Qos=${topicQos[i]}" + " PublishQos=${iQos}")
                    }
                    iQos++
                }
                i++
            }
        } catch (e: Exception) {
            e.printStackTrace()
            @Assert("", e.toString())
        } finally {
            if (mqttClient.isSome()) {
                info1("Disconnecting...")
                mqttClient.getOrThrow().disconnect()
                info1("Close...")
                mqttClient.getOrThrow().close()
            }
        }
    }

    @TestCase
    public func testMultipleClients_ws(): Unit {
        var methodName: String = "testMultipleClients_ws"
        var publishers: Int64 = 2
        var subscribers: Int64 = 10
        var mqttPublisher = Array<?IMqttClient>(2, item: None)
        var mqttSubscriber = Array<?IMqttClient>(10, item: None)
        try {
            var topicNames: Array<String> = ["testMultipleClients_ws /Topic"]
            var topicQos: Array<Int64> = [0]

            var mqttTopic = Array<?MqttTopic>(mqttPublisher.size, item: None)
            var i = 0
            while (i < mqttPublisher.size) {
                mqttPublisher[i] = MqttClient(serverURI_ws, "MultiPub${i}")
                info1("Connecting...(serverURI:" + serverURI_ws + ", ClientId: MultiPub${i}")
                mqttPublisher[i].getOrThrow().connect()
                mqttTopic[i] = mqttPublisher[i].getOrThrow().getTopic(topicNames[0])
                i++
            }

            var mqttV3Receiver = Array<?MqttV3Receiver>(mqttSubscriber.size, item: None)
            i = 0
            while (i < mqttSubscriber.size) {
                mqttSubscriber[i] = MqttClient(serverURI_ws, "MultiSubscriber${i}")
                mqttV3Receiver[i] = MqttV3Receiver(mqttSubscriber[i].getOrThrow(), false)
                info1("Assigning callback...")
                mqttSubscriber[i].getOrThrow().setCallback(mqttV3Receiver[i].getOrThrow())
                info1("Connecting...(serverURI:" + serverURI_ws + ", ClientId: MultiSubscriber${i}")
                mqttSubscriber[i].getOrThrow().connect()
                info1("Subcribing to..." + topicNames[0])
                mqttSubscriber[i].getOrThrow().subscribe(topicNames, topicQos)
                i++
            }

            var iMessage = 0
            while (iMessage < 10) {
                var payload: Array<Byte> = ("Message ${iMessage}").toArray()
                var i = 0
                while (i < mqttPublisher.size) {
                    info1("Publishing to..." + topicNames[0])
                    mqttTopic[i].getOrThrow().publish(payload, 0, false)
                    i++
                }
                i = 0
                while (i < mqttSubscriber.size) {
                    var ii = 0
                    while (ii < mqttPublisher.size) {
                        var ok = mqttV3Receiver[i].getOrThrow().validateReceipt(topicNames[0], 0, payload)
                        if (!ok) {
                            throw Exception("Receive failed")
                        }
                        ii++
                    } // for publishers...
                    i++
                } // for subscribers...
                iMessage++
            } // for messages...
            sleep(Duration.second * 2)
        } catch (e: Exception) {
            throw e
        } finally {
            var i = 0
            while (i < mqttPublisher.size) {
                info1("Disconnecting...MultiPub${i}")
                mqttPublisher[i].getOrThrow().disconnect()
                info1("Close...")
                sleep(Duration.second * 2)
                mqttPublisher[i].getOrThrow().close()
                i++
            }
            i = 0
            while (i < mqttSubscriber.size) {
                info1("Disconnecting...MultiSubscriber${i}")
                mqttSubscriber[i].getOrThrow().disconnect()
                info1("Close...")
                sleep(Duration.second * 2)
                mqttSubscriber[i].getOrThrow().close()
                i++
            }

            sleep(Duration.millisecond * 5000)
        }
    }

    @TestCase
    public func testMultipleClients_wss(): Unit {
        var methodName: String = "testMultipleClients_wss"
        var publishers: Int64 = 2
        var subscribers: Int64 = 10
        var mqttPublisher = Array<?IMqttClient>(2, item: None)
        var mqttSubscriber = Array<?IMqttClient>(10, item: None)
        try {
            var topicNames: Array<String> = ["testMultipleClients_wss /Topic"]
            var topicQos: Array<Int64> = [0]

            var mqttTopic = Array<?MqttTopic>(mqttPublisher.size, item: None)
            var i = 0
            while (i < mqttPublisher.size) {
                mqttPublisher[i] = MqttClient(serverURI_wss, "MultiPub${i}")
                info1("Connecting...(serverURI:" + serverURI_wss + ", ClientId: MultiPub${i}")
                mqttPublisher[i].getOrThrow().connect()
                mqttTopic[i] = mqttPublisher[i].getOrThrow().getTopic(topicNames[0])
                i++
            }

            var mqttV3Receiver = Array<?MqttV3Receiver>(mqttSubscriber.size, item: None)
            i = 0
            while (i < mqttSubscriber.size) {
                mqttSubscriber[i] = MqttClient(serverURI_wss, "MultiSubscriber${i}")
                mqttV3Receiver[i] = MqttV3Receiver(mqttSubscriber[i].getOrThrow(), false)
                info1("Assigning callback...")
                mqttSubscriber[i].getOrThrow().setCallback(mqttV3Receiver[i].getOrThrow())
                info1("Connecting...(serverURI:" + serverURI_wss + ", ClientId: MultiSubscriber${i}")
                mqttSubscriber[i].getOrThrow().connect()
                info1("Subcribing to..." + topicNames[0])
                mqttSubscriber[i].getOrThrow().subscribe(topicNames, topicQos)
                i++
            }

            var iMessage = 0
            while (iMessage < 10) {
                var payload: Array<Byte> = ("Message ${iMessage}").toArray()
                var i = 0
                while (i < mqttPublisher.size) {
                    info1("Publishing to..." + topicNames[0])
                    mqttTopic[i].getOrThrow().publish(payload, 0, false)
                    i++
                }
                i = 0
                while (i < mqttSubscriber.size) {
                    var ii = 0
                    while (ii < mqttPublisher.size) {
                        var ok = mqttV3Receiver[i].getOrThrow().validateReceipt(topicNames[0], 0, payload)
                        if (!ok) {
                            throw Exception("Receive failed")
                        }
                        ii++
                    } // for publishers...
                    i++
                } // for subscribers...
                iMessage++
            } // for messages...
        } catch (e: Exception) {
            throw e
        } finally {
            var i = 0
            while (i < mqttPublisher.size) {
                info1("Disconnecting...MultiPub${i}")
                mqttPublisher[i].getOrThrow().disconnect()
                info1("Close...")
                mqttPublisher[i].getOrThrow().close()
                i++
            }
            i = 0
            while (i < mqttSubscriber.size) {
                info1("Disconnecting...MultiSubscriber${i}")
                mqttSubscriber[i].getOrThrow().disconnect()
                info1("Close...")
                mqttSubscriber[i].getOrThrow().close()
                i++
            }

            sleep(Duration.millisecond * 5000)
        }
    }

    @TestCase
    public func testCleanStart_ws(): Unit {
        var methodName: String = "testCleanStart_ws"
        var mqttClient: ?MqttClient = None
        try {
            mqttClient = MqttClient(serverURI_ws, methodName)
            var mqttClient = mqttClient.getOrThrow()
            var mqttV3Receiver = MqttV3Receiver(mqttClient, false)
            mqttClient.setCallback(mqttV3Receiver)
            var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
            // Clean start: true  - The broker cleans up all client state, including subscriptions, when the client is disconnected.
            // Clean start: false - The broker remembers all client state, including subscriptions, when the client is disconnected.
            //                      Matching publications will get queued in the broker whilst the client is disconnected.
            // For Mqtt V3 cleanSession=false, implies new subscriptions are durable.
            mqttConnectOptions.setCleanSession(false)
            info1("Connecting...(serverURI:" + serverURI_ws + ", ClientId:" + methodName + ", cleanSession: false")
            mqttClient.connect(mqttConnectOptions)

            var topicNames: Array<String> = ["testCleanStart_ws /Topic"]
            var topicQos: Array<Int64> = [0]
            info1("Subscribing to..." + topicNames[0])
            mqttClient.subscribe(topicNames, topicQos)

            var payload: Array<Byte> = ("Message payload " + className + "." + methodName + " First").toArray()
            var mqttTopic: MqttTopic = mqttClient.getTopic(topicNames[0])
            info1("Publishing to..." + topicNames[0])
            mqttTopic.publish(payload, 1, false)
            var ok = mqttV3Receiver.validateReceipt(topicNames[0], 0, payload)
            if (!ok) {
                throw Exception("Receive failed")
            }

            // Disconnect and reconnect to make sure the subscription and all queued messages are cleared.
            info1("Disconnecting...")
            mqttClient.disconnect()
            info1("Close")
            mqttClient.close()

            // Send a message from another client, to our durable subscription.
            mqttClient = MqttClient(serverURI_ws, methodName + "Other")
            mqttV3Receiver = MqttV3Receiver(mqttClient, false)
            info1("Assigning callback...")
            mqttClient.setCallback(mqttV3Receiver)
            mqttConnectOptions = MqttConnectOptions()
            mqttConnectOptions.setCleanSession(true)
            info1("Connecting...(serverURI:" + serverURI_ws + ", ClientId:" + methodName + "Other, cleanSession: true")
            mqttClient.connect(mqttConnectOptions)
            // Receive the publication so that we can be sure the first client has also received it.
            // Otherwise the first client may reconnect with its clean session before the message has arrived.
            info1("Subscribing to..." + topicNames[0])
            mqttClient.subscribe(topicNames, topicQos)
            payload = ("Message payload " + className + "." + methodName + " Other client").toArray()
            mqttTopic = mqttClient.getTopic(topicNames[0])
            info1("Publishing to..." + topicNames[0])
            mqttTopic.publish(payload, 1, false)
            ok = mqttV3Receiver.validateReceipt(topicNames[0], 0, payload)
            if (!ok) {
                throw Exception("Receive failed")
            }
            info1("Disconnecting...")
            mqttClient.disconnect()
            info1("Close...")
            mqttClient.close()

            // Reconnect and check we have no messages.
            mqttClient = MqttClient(serverURI_ws, methodName)
            mqttV3Receiver = MqttV3Receiver(mqttClient, false)
            info1("Assigning callback...")
            mqttClient.setCallback(mqttV3Receiver)
            mqttConnectOptions = MqttConnectOptions()
            mqttConnectOptions.setCleanSession(true)
            info1("Connecting...(serverURI:" + serverURI_ws + ", ClientId:" + methodName + ", cleanSession: true")
            mqttClient.connect(mqttConnectOptions)
            var receivedMessage = mqttV3Receiver.receiveNext(100)
            if (receivedMessage.isSome()) {
                throw Exception("Receive messaqe:" + String.fromUtf8(receivedMessage.getOrThrow().message.getPayload()))
            }

            // Also check that subscription is cancelled.
            payload = ("Message payload " + className + "." + methodName + " Cancelled Subscription").toArray()
            mqttTopic = mqttClient.getTopic(topicNames[0])
            info1("Publishing to..." + topicNames[0])
            mqttTopic.publish(payload, 1, false)

            receivedMessage = mqttV3Receiver.receiveNext(100)
            if (receivedMessage.isSome()) {
                info1("Message I shouldn't have: " + String.fromUtf8(receivedMessage.getOrThrow().message.getPayload()))
                throw Exception("Receive messaqe:" + String.fromUtf8(receivedMessage.getOrThrow().message.getPayload()))
            }
        } catch (e: Exception) {
            throw e
        } finally {
            try {
                info1("Disconnecting...")
                mqttClient.getOrThrow().disconnect()
            } catch (exception: Exception) {
                // do nothing
            }

            try {
                info1("Close...")
                mqttClient.getOrThrow().close()
            } catch (exception: Exception) {
                // do nothing
            }
        }
    }

    @TestCase
    public func testCleanStart_wss(): Unit {
        var methodName: String = "testCleanStart_wss"
        var mqttClient: ?MqttClient = None
        try {
            mqttClient = MqttClient(serverURI_wss, methodName)
            var mqttClient = mqttClient.getOrThrow()
            var mqttV3Receiver = MqttV3Receiver(mqttClient, false)
            mqttClient.setCallback(mqttV3Receiver)
            var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
            // Clean start: true  - The broker cleans up all client state, including subscriptions, when the client is disconnected.
            // Clean start: false - The broker remembers all client state, including subscriptions, when the client is disconnected.
            //                      Matching publications will get queued in the broker whilst the client is disconnected.
            // For Mqtt V3 cleanSession=false, implies new subscriptions are durable.
            mqttConnectOptions.setCleanSession(false)
            info1("Connecting...(serverURI:" + serverURI_wss + ", ClientId:" + methodName + ", cleanSession: false")
            mqttClient.connect(mqttConnectOptions)

            var topicNames: Array<String> = ["testCleanStart_ws /Topic"]
            var topicQos: Array<Int64> = [0]
            info1("Subscribing to..." + topicNames[0])
            mqttClient.subscribe(topicNames, topicQos)

            var payload: Array<Byte> = ("Message payload " + className + "." + methodName + " First").toArray()
            var mqttTopic: MqttTopic = mqttClient.getTopic(topicNames[0])
            info1("Publishing to..." + topicNames[0])
            mqttTopic.publish(payload, 1, false)
            var ok = mqttV3Receiver.validateReceipt(topicNames[0], 0, payload)
            if (!ok) {
                throw Exception("Receive failed")
            }

            // Disconnect and reconnect to make sure the subscription and all queued messages are cleared.
            info1("Disconnecting...")
            mqttClient.disconnect()
            info1("Close")
            mqttClient.close()

            // Send a message from another client, to our durable subscription.
            mqttClient = MqttClient(serverURI_wss, methodName + "Other")
            mqttV3Receiver = MqttV3Receiver(mqttClient, false)
            info1("Assigning callback...")
            mqttClient.setCallback(mqttV3Receiver)
            mqttConnectOptions = MqttConnectOptions()
            mqttConnectOptions.setCleanSession(true)
            info1("Connecting...(serverURI:" + serverURI_wss + ", ClientId:" + methodName + "Other, cleanSession: true")
            mqttClient.connect(mqttConnectOptions)
            // Receive the publication so that we can be sure the first client has also received it.
            // Otherwise the first client may reconnect with its clean session before the message has arrived.
            info1("Subscribing to..." + topicNames[0])
            mqttClient.subscribe(topicNames, topicQos)
            payload = ("Message payload " + className + "." + methodName + " Other client").toArray()
            mqttTopic = mqttClient.getTopic(topicNames[0])
            info1("Publishing to..." + topicNames[0])
            mqttTopic.publish(payload, 1, false)
            ok = mqttV3Receiver.validateReceipt(topicNames[0], 0, payload)
            if (!ok) {
                throw Exception("Receive failed")
            }
            info1("Disconnecting...")
            mqttClient.disconnect()
            info1("Close...")
            mqttClient.close()

            // Reconnect and check we have no messages.
            mqttClient = MqttClient(serverURI_wss, methodName)
            mqttV3Receiver = MqttV3Receiver(mqttClient, false)
            info1("Assigning callback...")
            mqttClient.setCallback(mqttV3Receiver)
            mqttConnectOptions = MqttConnectOptions()
            mqttConnectOptions.setCleanSession(true)
            info1("Connecting...(serverURI:" + serverURI_wss + ", ClientId:" + methodName + ", cleanSession: true")
            mqttClient.connect(mqttConnectOptions)
            var receivedMessage = mqttV3Receiver.receiveNext(100)
            if (receivedMessage.isSome()) {
                throw Exception("Receive messaqe:" + String.fromUtf8(receivedMessage.getOrThrow().message.getPayload()))
            }

            // Also check that subscription is cancelled.
            payload = ("Message payload " + className + "." + methodName + " Cancelled Subscription").toArray()
            mqttTopic = mqttClient.getTopic(topicNames[0])
            info1("Publishing to..." + topicNames[0])
            mqttTopic.publish(payload, 1, false)

            receivedMessage = mqttV3Receiver.receiveNext(100)
            if (receivedMessage.isSome()) {
                info1("Message I shouldn't have: " + String.fromUtf8(receivedMessage.getOrThrow().message.getPayload()))
                throw Exception("Receive messaqe:" + String.fromUtf8(receivedMessage.getOrThrow().message.getPayload()))
            }
        } catch (e: Exception) {
            throw e
        } finally {
            try {
                info1("Disconnecting...")
                mqttClient.getOrThrow().disconnect()
            } catch (exception: Exception) {
                // do nothing
            }

            try {
                info1("Close...")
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
