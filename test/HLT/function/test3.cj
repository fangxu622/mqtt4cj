// 3rd_party_lib:mqtt4cj/build/mqtt4cj
// 3rd_party_lib_ohos:mqtt4cj/build/aarch64-linux-ohos/release/mqtt4cj
from mqtt4cj import mqttv3.*
from std import time.*
from std import collection.*
from std import sync.*

let serverURI = "ws://broker.emqx.io:8083/mqtt"

@Test
public class Tester {
    @TestCase
    func t1(): Unit {
        let mqttClient = MqttClient(serverURI, "Publish")
        mqttClient.connect()
        let message =  MqttMessage(b"do one thing")
        sleep(500 * Duration.millisecond)
        mqttClient.publish("id", message)
        mqttClient.disconnect()
        mqttClient.close()
        // sleep(500 * Duration.millisecond)
        try {
            mqttClient.publish("id", message)
        } catch (e: Exception) {
            @Assert(e.toString().contains("Client is not connected"))
        }
    }

    @TestCase
    func t2(): Unit {
        let mqttClient = MqttClient(serverURI, "Publish")
        mqttClient.connect()
        let message =  MqttMessage(b"do one thing")
        sleep(500 * Duration.millisecond)
        mqttClient.publish("id", message)
        var token: Array<IMqttDeliveryToken> = mqttClient.getPendingDeliveryTokens()
        println(token[0].getMessageId())
        mqttClient.disconnect()
        mqttClient.close()
    }
}
