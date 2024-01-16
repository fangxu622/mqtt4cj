// 3rd_party_lib:mqtt4cj/build/mqtt4cj
// 3rd_party_lib_ohos:mqtt4cj/build/aarch64-linux-ohos/release/mqtt4cj
from mqtt4cj import mqttv3.*
from std import time.*
from std import collection.*
from std import sync.*

let serverURI = "ws://broker.emqx.io:8083/mqtt"

func CreatePublishWithQos0(methodName: String, topic: String) {
    let mqttClient = MqttClient(serverURI, methodName)
    mqttClient.connect()
    sleep(500 * Duration.millisecond)
    mqttClient.publish(topic, b"do one thing0", 0, false)
}

func CreatePublishWithQos1(methodName: String, topic: String) {
    let mqttClient = MqttClient(serverURI, methodName)
    mqttClient.connect()
    sleep(500 * Duration.millisecond)
    mqttClient.publish(topic, b"do one thing1", 1, false)
}

func CreatePublishWithQos2(methodName: String, topic: String) {
    let mqttClient = MqttClient(serverURI, methodName)
    mqttClient.connect()
    sleep(500 * Duration.millisecond)
    mqttClient.publish(topic, b"do one thing2", 2, false)
}

@Test
public class Tester {
    @TestCase
    func t1(): Unit {
        spawn { =>
            CreatePublishWithQos2("Publish2", "id5")
        }
        spawn { =>
            CreatePublishWithQos1("Publish1", "id5")
        }
        spawn { =>
            CreatePublishWithQos0("Publish0", "id5")
        }

       let methodName: String = "subscribe"
        let mqttClient = MqttClient(serverURI, methodName)
        mqttClient.connect()
        mqttClient.subscribe("id5", MsgListener())
        sleep(Duration.second)
        mqttClient.disconnect()
        mqttClient.close()
    }

    @TestCase
    func t2(): Unit {
        spawn { =>
            CreatePublishWithQos1("Publish11", "id6")
        }
        spawn { =>
            CreatePublishWithQos2("Publish22", "id6")
        }
        spawn { =>
            CreatePublishWithQos0("Publish00", "id6")
        }

        let methodName: String = "subscribe"
        let mqttClient = MqttClient(serverURI, methodName)
        mqttClient.connect()
        mqttClient.subscribe("id6", MsgListener())
        sleep(Duration.second)
        mqttClient.disconnect()
        mqttClient.close()
    }
}

class MsgListener <: IMqttMessageListener {
    public func messageArrived(topic: String, msg: MqttMessage): Unit {
        println("${topic}: ${msg.toString()}")
        @Assert(msg.toString().contains("do one thing"))
    }
}