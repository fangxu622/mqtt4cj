// EXEC: cjc %import-path %L %l %f 
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import time.*
from std import collection.*
from std import sync.*

var testFinished = false
var messageCount = 5
let serverURI = "ws://broker.emqx.io:8083/mqtt"
var topicFilter: String = "testtopic/${DateTime.now().nanosecond}"
let myListener: listener = listener()
let myOnPublish: onPublish = onPublish(1)
let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "")
func info1(str: ToString): Unit {
    log.info("", "", str.toString())
}
func error1(str: ToString): Unit {
    log.error("", "", str.toString())
}

class onDisconnect <: IMqttActionListener {
    let testno: Int64
    init(testno: Int64) {
        this.testno = testno
    }
    public func onSuccess(token: IMqttToken): Unit {
        let methodName: String = "onDisconnect.onSuccess"
        info1("onDisconnect: test no ${testno} ${methodName}")

        if (testno == 1) {
            testFinished = true
        } else {
            error1("Wrong test numnber:" + methodName)
            testFinished = true
        }
    }
    public func onFailure(asyncActionToken: IMqttToken, exception: Exception): Unit {
        let methodName: String = "onDisconnect.onFailure"
        info1("onDisconnect: test no ${testno} ${methodName}")
        testFinished = true
    }
}

class listener <: IMqttMessageListener {
    let messages: ArrayList<MqttMessage>
    let messagesLock = Monitor()
    let hashCode = DateTime.now().nanosecond
    public init() {
        messages = ArrayList<MqttMessage>()
    }
    public func messageArrived(topic: String, message: MqttMessage): Unit {
        let msgstr: String = String.fromUtf8(message.getPayload())
        info1("message arrived: '${msgstr}' ${this.hashCode} ${(if(message.isDuplicate()){"duplicate"}else{""})}")

        if (!message.isDuplicate()) {
            synchronized(messagesLock) {
                if (msgstr != "might cancel") {
                    info1("add message ${message}")
                    messages.append(message)
                    messagesLock.notifyAll()
                }
            }
        }
    }
}

class onPublish <: IMqttActionListener {
    let testno: Int64
    var count: Int64
    init(testno: Int64) {
        this.testno = testno
        count = 0
    }
    public func onSuccess(token: IMqttToken): Unit {
        let methodName: String = "onPublish.onSuccess"
        info1("${methodName}: onPublish")

        let client = token.getClient().getOrThrow()
        if (testno == 1) {
            try {
                count++
                if (count < messageCount) {
                    client.publish(topicFilter, b"my data", 2, false, None, myOnPublish)
                } else {
                    let tokenToRemove1: IMqttDeliveryToken = client.publish(
                        topicFilter,
                        b"might cancel",
                        1,
                        false,
                        None,
                        myOnPublish
                    )
                    let res1_1: Bool = client.removeMessage(tokenToRemove1)
                    assert("message (QoS1) removed", res1_1)
                    let res1_2: Bool = client.removeMessage(tokenToRemove1)
                    assert("already removed message (QoS1) shoudn't be removed", res1_2 == false)
                    let tokenToRemove2: IMqttDeliveryToken = client.publish(
                        topicFilter,
                        b"might cancel",
                        2,
                        false,
                        None,
                        myOnPublish
                    )
                    let res2_1: Bool = client.removeMessage(tokenToRemove2)
                    assert("message (QoS2) removed", res2_1)
                    let res2_2: Bool = client.removeMessage(tokenToRemove2)
                    assert("already removed message (QoS2) shoudn't be removed", res2_2 == false)
                    info1("${methodName}: all messages published")
                    testFinished = true
                }
            } catch (exception: Exception) {
                info1("caught exception:${exception}")
                error1("Failed:${methodName} exception=${exception}")
            }
        } else {
            error1("Wrong test numnber:" + methodName)
            testFinished = true
        }
    }
    public func onFailure(asyncActionToken: IMqttToken, exception: Exception): Unit {
        let methodName: String = "onPublish.onFailure"
        info1("onPublish failure, test no ${testno} ${methodName}")
        testFinished = true
    }
}

class onSubscribe <: IMqttActionListener {
    let testno: Int64
    init(testno: Int64) {
        this.testno = testno
    }
    public func onSuccess(token: IMqttToken): Unit {
        let methodName: String = "onSubscribe.onSuccess"
        info1("${methodName}: onSubscribe")

        if (testno == 1) {
            try {
                token.getClient().getOrThrow().publish(topicFilter, b"my data", 2, false, myListener, myOnPublish)
            } catch (exception: Exception) {
                info1("caught exception:${exception}")
                error1("Failed:${methodName} exception=${exception}")
            }
        } else {
            error1("Wrong test numnber:" + methodName)
            testFinished = true
        }
    }
    public func onFailure(asyncActionToken: IMqttToken, exception: Exception): Unit {
        let methodName: String = "onSubscribe.onFailure"
        info1("Subscribe failure, test no ${testno} ${methodName}")
        testFinished = true
    }
}

class onConnect <: IMqttActionListener {
    let testno: Int64
    init(testno: Int64) {
        this.testno = testno
    }
    public func onSuccess(token: IMqttToken): Unit {
        let methodName: String = "onConnect.onSuccess"
        info1("${methodName}: onConnect")

        try {
            if (testno == 1) {
                token.getClient().getOrThrow().subscribe(topicFilter, 2, None, onSubscribe(1), myListener)
            } else {
                error1("Wrong test numnber:" + methodName)
                testFinished = true
            }
        } catch (exception: Exception) {
            info1("caught exception:${exception}")
            error1("Failed:${methodName} exception=${exception}")
            testFinished = true
        }
    }
    public func onFailure(asyncActionToken: IMqttToken, exception: Exception): Unit {
        let methodName: String = "onConnect.onFailure"
        info1("connect failure:${exception}")
        error1("onConnect:${methodName} exception=${exception}")
        testFinished = true
    }
}

func assert(msg: String, res: Bool): Unit {
    if (!res) {
        error1("Failed:${msg}")
    }
}

@Test
public class Tester {
    @TestCase
    public func t1(): Unit {
        let mem = MemoryPersistence()
        mem.open("clientId", "serverURI")
        let methodName = "t1"
        let serverURI = "ws://broker.emqx.io:8083/mqtt"
        let mqttClient = MqttAsyncClient.build(serverURI, "clientId")
        try {
            mqttClient.connect(None, onConnect(1))
            info1("Connecting...(serverURI:${serverURI}, ClientId:${mqttClient.getClientId()})")

            var count = 1
            while (!testFinished && count < 80) {
                sleep(Duration.millisecond * 500)
                count++
            }
            info1("${methodName}: all Messages published ${testFinished}")
            assert("Callbacks not called", testFinished)

            count = 1
            while (myListener.messages.size < messageCount && count < 10) {
                sleep(Duration.millisecond * 500)
                count++
            }
            info1("${methodName}: all messages received ${myListener.messages.size} ${messageCount} ${myListener.messages.size == messageCount}")
            assert("All messages received", myListener.messages.size == messageCount)

            testFinished = false

            info1("Disconnecting...(serverURI:${serverURI}, ClientId:${mqttClient.getClientId()})")
            let disctoken = mqttClient.disconnect(Duration.millisecond * 30000, None, onDisconnect(1))
            info1("Disconnecting...waiting for completion")
            disctoken.waitForCompletion()
            info1("Disconnecting...got completion")

            count = 1
            while (!testFinished && count < 80) {
                sleep(Duration.millisecond * 500)
                count++
            }
            assert("disconnect Callbacks not called", testFinished)
        } catch (exception: Exception) {
            info1("Exception thrown ${exception}")
            info1("caught exception:${exception}")
            error1("Failed:${methodName} exception=${exception}")
        } finally {
            info1("Close...")
            mqttClient.close()
        }
        info1(1)
        error1("2")

        let options = MqttConnectOptions()
    }
    @TestCase
    public func t2(): Unit {
        info1("---\n---\n---\n---\n")
        let mqttClient = MqttAsyncClient.build(serverURI, "clientId")
        mqttClient.connect(None, None)
        sleep(Duration.second)
        try {
        mqttClient.subscribe(topicFilter, 2, None, None, None)
        } catch(e: NoneValueException) {}
    }
}

main(): Int64 {
    let tester = Tester()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}
