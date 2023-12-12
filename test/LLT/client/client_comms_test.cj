// EXEC: cjc %import-path %L %l %f 
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import time.*
from std import sync.*

main(): Int64 {
    let tester = Tester()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class Tester {
    @TestCase
    public func t6(): Unit {
        let mem = MemoryPersistence()
        mem.open("clientId", "serverURI")

        let client = MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", "clientId")

        let options = MqttConnectOptions()
        options.setMqttVersion(MqttConnectOptions.MQTT_VERSION_3_1_1)

        let netModule: NetworkModule = NetworkModuleService.createInstance(
            client.getServerURI(),
            options,
            client.getClientId()
        )

        let connCallback = MyCallback()

        let token: MqttToken = MqttToken(client.getClientId())
        // token.setActionCallback(connCallback)

        let comms = ClientComms.build(client, mem, TimerPingSender(), SystemHighResolutionTimer())
        comms.setCallback(connCallback)
        // comms.checkForActivity(pingCallback)
        comms.setNetworkModules([netModule])
        comms.setNetworkModuleIndex(0)
        comms.connect(options, token)

        sleep(Duration.second * 1)

        let tokenSub: MqttToken = MqttToken(client.getClientId())
        tokenSub.setActionCallback(MyListener())

        let topicFilters = ["testtopic/#"]
        let qos = [1]
        tokenSub.internalTok.setTopics(topicFilters)
        let register: MqttSubscribe = MqttSubscribe(topicFilters, qos)

        comms.sendNoWait(register, tokenSub)

        // start zyf add mqttTopic llt
        var topic = MqttTopic("mymsg", comms)
        let mqttDeliveryToken = topic.publish(MqttMessage(b"asd"))
        @PowerAssert(topic.getName() == "mymsg")
        @PowerAssert(topic.toString() == "mymsg")

        let arr = mqttDeliveryToken.getMessage().getOrThrow().getPayload()
        @PowerAssert(arr == [97, 115, 100])

        let mqttDeliveryToken2 = topic.publish([97, 115, 100], 0, false)
        let arr2 = mqttDeliveryToken2.getMessage().getOrThrow().getPayload()
        @PowerAssert(arr2 == [97, 115, 100])
        // end
        sleep(Duration.second * 1)
    }
}
class MyCallback <: MqttCallbackExtended {
    public func connectionLost(cause: Exception): Unit {
        println("connectionLost")
    }
    public func messageArrived(topic: String, message: MqttMessage): Unit {
        println("messageArrived")
    }
    public func deliveryComplete(token: IMqttDeliveryToken): Unit {
        println("deliveryComplete")
    }
    public func connectComplete(reconnect: Bool, serverURI: String): Unit {
        println("connectComplete")
    }
}
class MyListener <: IMqttActionListener {
    public func onSuccess(asyncActionToken: IMqttToken): Unit {
        println("onSuccess")
    }
    public func onFailure(asyncActionToken: IMqttToken, exception: Exception): Unit {
        println("onFailure")
    }
}
class SystemHighResolutionTimer <: HighResolutionTimer {
    public func duration(): Duration {
        return DateTime.now().toUnixTimeStamp()
    }
}