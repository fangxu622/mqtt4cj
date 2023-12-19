// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import time.*
from std import collection.*
from std import sync.*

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
    tester.t2()
    tester.t3()
    tester.t4()
    tester.t5()
    tester.t6()
    tester.t7()
    0
}

@Test
public class Tester {
    @TestCase
    func t1(): Unit {
        let methodName: String = "t1"
        let mqttClient = MqttAsyncClient.build(serverURI, methodName)
        try {
            var connectToken: IMqttToken
            var disconnectToken: IMqttToken

            connectToken = mqttClient.connect(None, None)
            info1("Connecting...(serverURI: ${serverURI}, ClientId:${methodName}")
            connectToken.waitForCompletion()

            disconnectToken = mqttClient.disconnect(None, None)
            info1("Disconnecting...")
            disconnectToken.waitForCompletion()

            connectToken = mqttClient.connect(None, None)
            info1("Connecting...(serverURI: ${serverURI}, ClientId:${methodName}")
            connectToken.waitForCompletion()

            disconnectToken = mqttClient.disconnect(None, None)
            info1("Disconnecting...")
            disconnectToken.waitForCompletion()
        } catch (exception: Exception) {
            info1("caught exception:${exception}")
            error1("Failed:${methodName} exception=${exception}")
        } finally {
            info1("Close...")
            mqttClient.close()
        }
    }

    @TestCase
    func t2(): Unit {
        let methodName: String = "t2"
        let client = MqttAsyncClient.build(serverURI, methodName)
        let max_loop_count = 50
        try {
            var token: IMqttToken

            for (i in 0..max_loop_count) {
                token = client.connect()
                token.waitForCompletion()
                token = client.disconnect()
                token.waitForCompletion()
            }
        } catch (exception: Exception) {
            info1("caught exception:${exception}")
            error1("Failed:${methodName} exception=${exception}")
        } finally {
            if (client.isConnected()) {
                client.disconnectForcibly(Duration.millisecond * 200)
            }
            info1("Close...")
            client.close()
        }
    }
    @TestCase
    func t3(): Unit {
        let methodName: String = "t3"
        let mqttClient = MqttAsyncClient.build(serverURI, methodName)
        try {
            var connectToken: IMqttToken
            var subToken: IMqttToken
            var pubToken: IMqttDeliveryToken
            var disconnectToken: IMqttToken

            connectToken = mqttClient.connect(None, None)
            info1("Connecting...(serverURI: ${serverURI}, ClientId:${methodName}")
            connectToken.waitForCompletion()

            disconnectToken = mqttClient.disconnect(None, None)
            info1("Disconnecting...")
            disconnectToken.waitForCompletion()

            var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
            mqttConnectOptions.setCleanSession(false)
            connectToken = mqttClient.connect(mqttConnectOptions, None, None)
            info1("Connecting...(serverURI: ${serverURI}, ClientId:${methodName}, cleanSession: false")
            connectToken.waitForCompletion()

            subToken = mqttClient.subscribe([topicFilter], [2], None, None, None)
            info1("Subscribing to...${topicFilter}")
            subToken.waitForCompletion()
            pubToken = mqttClient.publish(topicFilter, b"my data", 2, false, None, None)
            info1("Publishing to...${topicFilter}")
            pubToken.waitForCompletion()

            disconnectToken = mqttClient.disconnect(None, None)
            info1("Disconnecting...")
            disconnectToken.waitForCompletion()
        } catch (exception: Exception) {
            info1("caught exception:${exception}")
            error1("Failed:${methodName} exception=${exception}")
        } finally {
            info1("Close...")
            mqttClient.close()
        }
    }

    @TestCase
    func t4(): Unit {
        let methodName: String = "t4"
        let mqttClient = MqttAsyncClient.build(serverURI, methodName)
        try {
            var connectToken: IMqttToken
            var subToken: IMqttToken
            var unsubToken: IMqttToken
            var pubToken: IMqttDeliveryToken

            connectToken = mqttClient.connect(None, None)
            info1("Connecting...(serverURI: ${serverURI}, ClientId:${methodName}")
            connectToken.waitForCompletion()

            let largeSize = 1000
            let message = Array<UInt8>(1000, item: b's')

            subToken = mqttClient.subscribe([topicFilter], [2], None, None)
            info1("Subscribing to...${topicFilter}")
            subToken.waitForCompletion()

            unsubToken = mqttClient.unsubscribe(topicFilter, None, None)
            info1("Unsubscribing from...${topicFilter}")
            unsubToken.waitForCompletion()

            subToken = mqttClient.subscribe([topicFilter], [2], None, None)
            info1("Subscribing to...${topicFilter}")
            subToken.waitForCompletion()

            pubToken = mqttClient.publish(topicFilter, message, 0, false, None, None)
            info1("Publishing to...${topicFilter}")
            pubToken.waitForCompletion()

            unsubToken = mqttClient.disconnect(None, None)
            info1("Disconnecting...")
            unsubToken.waitForCompletion()
        } catch (exception: Exception) {
            info1("caught exception:${exception}")
            error1("Failed:${methodName} exception=${exception}")
        } finally {
            info1("Close...")
            mqttClient.close()
        }
    }

    @TestCase
    func t5(): Unit {
        let methodName_pub: String = "t5_pub"
        let methodName_sub: String = "t5_sub"
        let publishers = 2
        let subscribers = 10
        var flag = true
        var connectToken: IMqttToken
        var subToken: IMqttToken
        var pubToken: IMqttDeliveryToken
        var disconnectToken: IMqttToken

        let initElement_pub = {
            a: Int64 => return MqttAsyncClient.build(serverURI, methodName_pub + a.toString())
        }
        var mqttPublisher = Array<IMqttAsyncClient>(publishers, initElement_pub)

        let initElement_sub = {
            a: Int64 => return MqttAsyncClient.build(serverURI, methodName_sub + a.toString())
        }
        var mqttSubscriber = Array<IMqttAsyncClient>(subscribers, initElement_sub)

        let initElement_call = {
            a: Int64 => return MyCallback()
        }
        var myCallbackList = Array<MyCallback>(subscribers, initElement_call)

        try {
            for (i in 0..mqttPublisher.size) {
                connectToken = mqttPublisher[i].connect(None, None)
                info1("Connecting...(serverURI: ${serverURI}, ClientId:${methodName_pub}${i}")
                connectToken.waitForCompletion()
            }

            for (i in 0..mqttSubscriber.size) {
                info1("Assigning callback...")
                mqttSubscriber[i].setCallback(myCallbackList[i])
                connectToken = mqttSubscriber[i].connect(None, None)
                info1("Connecting...(serverURI: ${serverURI}, ClientId: MultiSubscriber ${i})")
                connectToken.waitForCompletion()
                subToken = mqttSubscriber[i].subscribe([topicFilter], [2], None, None)
                info1("Subscribing to...${topicFilter}")
                subToken.waitForCompletion()
            }
            sleep(Duration.second * 2)
            for (i in 0..10) {
                let payload = ("my data" + i.toString())
                for (mqttPublish in mqttPublisher) {
                    pubToken = mqttPublish.publish(topicFilter, payload.toArray(), 0, false, None, None)
                    info1("Publishing to...${topicFilter}")
                    pubToken.waitForCompletion()
                }
            }

            sleep(Duration.second * 4)
            for (ii in 0..mqttSubscriber.size) { // 10
                let sb = StringBuilder()
                for (receivedMessage in myCallbackList[ii].getReceivedMessage()) {
                    sb.append(receivedMessage.getMessage().toString() + " ")
                }
                println(sb.toString())
                for (i in 0..10) {
                    let payload = ("my data" + i.toString())
                    let count = sb.toString().count(payload)
                    @Assert(count, publishers)
                }
            }
            sleep(Duration.second * 2)
        } catch (exception: Exception) {
            info1("caught exception:${exception}")
            error1("exception=${exception}")
            flag = false
        } finally {
            @Assert(flag, true)
            info1("Close...")
            for (mqttPublish in mqttPublisher) {
                disconnectToken = mqttPublish.disconnect(None, None)
                disconnectToken.waitForCompletion()
                mqttPublish.close()
            }
            for (mqttSub in mqttSubscriber) {
                disconnectToken = mqttSub.disconnect(None, None)
                disconnectToken.waitForCompletion()
                mqttSub.close()
            }
        }
    }

    @TestCase
    func t6(): Unit {
        let methodName: String = "t6"
        var flag = true
        var connectToken: IMqttToken
        var subToken: IMqttToken
        var pubToken: IMqttDeliveryToken
        var disconnectToken: IMqttToken
        var mqttClient: MqttAsyncClient = MqttAsyncClient.build(serverURI, methodName)

        try {
            var myCallback: MyCallback = MyCallback()
            mqttClient.setCallback(myCallback)
            var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
            mqttConnectOptions.setCleanSession(true)
            connectToken = mqttClient.connect(mqttConnectOptions, None, None)
            info1("Connecting...(serverURI: ${serverURI}, ClientId:${methodName}, cleanSession: false")
            connectToken.waitForCompletion()

            subToken = mqttClient.subscribe(["topicFilter"], [2], None, None, None)
            info1("Subscribing to...${topicFilter}")
            subToken.waitForCompletion()

            pubToken = mqttClient.publish("topicFilter", b"my data", 2, false, None, None)
            info1("Publishing to...${topicFilter}")
            pubToken.waitForCompletion()

            sleep(Duration.second * 2)
            for (receivedMessage in myCallback.getReceivedMessage()) {
                // println(receivedMessage.getMessage().toString())
                @Assert(receivedMessage.getMessage().toString(), "my data")
            }

            disconnectToken = mqttClient.disconnect(None, None)
            info1("Disconnecting...")
            disconnectToken.waitForCompletion()
            mqttClient.close()

            mqttClient = MqttAsyncClient.build(serverURI, methodName + "other")
            var myCallback2: MyCallback = MyCallback()
            mqttClient.setCallback(myCallback2)

            var mqttConnectOptions2: MqttConnectOptions = MqttConnectOptions()
            mqttConnectOptions2.setCleanSession(true)
            connectToken = mqttClient.connect(mqttConnectOptions2, None, None)
            info1("Connecting...(serverURI: ${serverURI}, ClientId:${methodName} other, cleanSession: false")
            connectToken.waitForCompletion()

            subToken = mqttClient.subscribe(["topicFilter"], [2], None, None, None)
            info1("Subscribing to...${topicFilter}")
            subToken.waitForCompletion()

            pubToken = mqttClient.publish("topicFilter", b"my data other", 2, false, None, None)
            info1("Publishing to...${topicFilter}")
            pubToken.waitForCompletion()
            sleep(Duration.second * 2)
            for (receivedMessage in myCallback2.getReceivedMessage()) {
                // println(receivedMessage.getMessage())
                @Assert(receivedMessage.getMessage().toString(), "my data other")
            }

            disconnectToken = mqttClient.disconnect(None, None)
            info1("Disconnecting...")
            disconnectToken.waitForCompletion()
            mqttClient.close()
        } catch (exception: Exception) {
            flag = false
            info1("caught exception:${exception}")
            error1("Failed:${methodName} exception=${exception}")
        } finally {
            @Assert(flag, true)
            info1("Close...")
            mqttClient.close()
        }
    }

    @TestCase
    func t7(): Unit {
        let methodName: String = "testConnectTimeout"
        let timeOut: Duration = Duration.millisecond * 5000
        let serverURINew = "tcp://iot.eclipse.org:22"
        var flag = true
        var connectToken: IMqttToken
        var mqttClient: ?MqttAsyncClient = None

        try {
            mqttClient = MqttAsyncClient.build(serverURINew, methodName)
            connectToken = mqttClient.getOrThrow().connect(MqttConnectOptions(), None, None)
            info1("Connecting...(serverURI: ${serverURINew}, ClientId:${methodName}, cleanSession: false")
            connectToken.waitForCompletion(timeOut)
            error1("Should throw an timeout exception.")
        } catch (e: Exception) {
            flag = false
            error1("Connect action failed as expected.")
        } finally {
            @Assert(flag, false)
        }

        try {
            connectToken = mqttClient.getOrThrow().connect(MqttConnectOptions(), None, None)
            info1("Connecting...(serverURI: ${serverURINew}, ClientId:${methodName}, cleanSession: false")
            connectToken.waitForCompletion(timeOut)
        } catch (e: Exception) {
            flag = false
            error1("Connect action failed as expected.")
        } finally {
            @Assert(flag, false)
        }
    }
}
class MyCallback <: MqttCallbackExtended {
    let className: String = "myCallback"

    private var receivedMessages: ArrayList<ReceivedMessage> = ArrayList<ReceivedMessage>()

    public func getReceivedMessage(): ArrayList<ReceivedMessage> {
        return receivedMessages
    }

    public func connectionLost(cause: Exception): Unit {
        println("connectionLost")
    }

    public func messageArrived(topic: String, message: MqttMessage): Unit {
        receivedMessages.append(ReceivedMessage(topic, message))
        println("messageArrived")
    }

    public func deliveryComplete(token: IMqttDeliveryToken): Unit {
        println("deliveryComplete")
    }

    public func connectComplete(reconnect: Bool, serverURI: String): Unit {
        println("connectComplete")
    }
}

class ReceivedMessage {
    private let topic: String

    private let message: MqttMessage

    public init(topic: String, message: MqttMessage) {
        this.topic = topic
        this.message = message
    }

    public func getMessage(): MqttMessage {
        return message
    }
}
