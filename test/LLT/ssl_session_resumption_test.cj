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
    let tester = SSLSessionResumptionTest()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class SSLSessionResumptionTest {
    let className = "SSLSessionResumptionTest"
    //let serverURI_ws = "ws://broker.emqx.io:8083"
    let serverURI_ssl = "ssl://broker.emqx.io:8883"
    let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "SendReceiveTest_ws")

    func info1(str: ToString): Unit {
        log.info("SendReceiveTest", "", str.toString())
    }
    func error(str: ToString): Unit {
        log.error("SendReceiveTest", "", str.toString())
    }

    @TestCase
    public func testSSLSessionInvalidated(): Unit {
        var options: MqttConnectOptions = MqttConnectOptions()

        var mqttClient: MqttClient = MqttClient(serverURI_ssl, "SSLSessionResumptionTest")

        info1("Connecting to: " + serverURI_ssl)
        mqttClient.connect(options)

        sleep(Duration.millisecond * 2000)

        info1("Disconnetting...")
        mqttClient.disconnect()

        sleep(Duration.millisecond * 2000)

        info1("Connecting again... Paho will not be able to perform an abbreviated SSL handshake")
        mqttClient.connect(options)

        sleep(Duration.millisecond * 2000)

        info1("Disconnetting...")
        mqttClient.disconnect()
    }
}
