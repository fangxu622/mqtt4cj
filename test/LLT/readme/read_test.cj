// EXEC: cjc %import-path %L %l %f 
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import time.*
from std import sync.*
from std import collection.*

let myListener: listener = listener()
let myOnPublish: onPublish = onPublish()
var isBool = false
main(): Int64 {
    let tester = Tester()
    // tester.t1()
    tester.t2()
    0
}

@Test
public class Tester {
    @TestCase
    @OverflowWrapping
    public func t1(): Unit {
        try {
            // var mqttClient: MqttAsyncClient = MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", "clientId")
            var mqttClient: MqttAsyncClient = MqttAsyncClient.build("ws://127.0.0.1:8083/mqtt", "clientId")
            var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
            mqttConnectOptions.setUserName("xx")
            var userpass = Array<Rune>(['f', 'a', 'k', 'e', 'r'])
            mqttConnectOptions.setPassword(userpass)

            let connectToken = mqttClient.connect(mqttConnectOptions, None, None)
            connectToken.waitForCompletion()

            let pubToken = mqttClient.publish("id_89_6361091", b"sss", 1, false, None, None)
            pubToken.waitForCompletion()

            let disconnectToken = mqttClient.disconnect(None, None)
            disconnectToken.waitForCompletion()
        } catch (e: MqttException) {
            println(7)
            println(e.toString())
        }

    }

    @TestCase
    public func t2(): Unit {
        var mqttClient: MqttAsyncClient = MqttAsyncClient.build("ws://broker.emqx.io:8083", "clientId_read_test")
        try {
            var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
            var duration = Duration.second * 30
            mqttConnectOptions.setKeepAliveInterval(duration)

            let connectToken = mqttClient.connect(mqttConnectOptions, None, onConnect())
            connectToken.waitForCompletion()

            sleep(Duration.second * 2)
            let disconnectToken = mqttClient.disconnect(None, None)
            disconnectToken.waitForCompletion()
            sleep(Duration.second * 2)
            @Assert(isBool, true)
        } catch (e: Exception) {
            @Assert("",e.toString())
        } finally {
            mqttClient.close()
        }

    }
}
class onConnect <: IMqttActionListener {
    public func onSuccess(token: IMqttToken): Unit {
        println("onConnect: onSuccess")
        try {
            token.getClient().getOrThrow().subscribe("id_89_6361091", 2, None, onSubscribe(), myListener)
        } catch (exception: Exception) {
            println(exception.toString())
        }
    }

    public func onFailure(asyncActionToken: IMqttToken, exception: Exception): Unit {
        println("onConnect: onFailure")
    }
}
class onSubscribe <: IMqttActionListener {
    public func onSuccess(token: IMqttToken): Unit {
        println("onSubscribe: onSuccess")
        try {
            let conToken = token.getClient().getOrThrow().publish("id_89_6361091", b"my data556", 2, false, None,
                myOnPublish)
            conToken.waitForCompletion()
        } catch (exception: Exception) {
            println("publish fail")
            println(exception.toString())
        }
    }
    public func onFailure(asyncActionToken: IMqttToken, exception: Exception): Unit {
        println("onSubscribe: onFailure")
    }
}

class onPublish <: IMqttActionListener {
    public func onSuccess(token: IMqttToken): Unit {
        println("onPublish: onSuccess")
    }
    public func onFailure(asyncActionToken: IMqttToken, exception: Exception): Unit {
        println("onPublish: onFailure")
    }
}
class listener <: IMqttMessageListener {
    public func messageArrived(topic: String, message: MqttMessage): Unit {
        let msgstr: String = String.fromUtf8(message.getPayload())
        @Assert(topic, "id_89_6361091")
        @Assert(msgstr, "my data556")
        isBool = true
    }
}
