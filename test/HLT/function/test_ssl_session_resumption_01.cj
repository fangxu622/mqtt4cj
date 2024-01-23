// 3rd_party_lib:mqtt4cj/build/release/mqtt4cj
// 3rd_party_lib_ohos:mqtt4cj/build/aarch64-linux-ohos/release/mqtt4cj
from mqtt4cj import mqttv3.*
from std import time.*
from std import collection.*
from std import io.*
from std import math.*
from std import sync.*
from std import socket.*
from std import console.*

@Test
public class SSLSessionResumptionTest {
    let className = "test_ssl_session_resumption_01"
    //let serverURI_ws = "ws://broker.emqx.io:8083"
    let serverURI_ssl = "ssl://broker.emqx.io:8883"
    let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, className)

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
