// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import time.*
from std import collection.*
from std import sync.*
from encoding import base64.*
from encoding import url.*
from encoding import hex.*
from net import http.*
from net import tls.*
from std import convert.*
from std import format.*
from std import fs.*
from std import io.*
from std import math.*
from std import overflow.*
from std import os.*
from std import os.posix.*
from std import regex.*
from std import socket.*
from std import sync.*
from std import unicode.*
from std import unittest.*
from std import unittest.testmacro.*
from std import runtime.*
from std import log.*
from std import console.*

main(): Int64 {
    let tester = Tester()
    tester.execute()
    tester.printResult()
    0
}
@Test
public class Tester {
    let serverURI = "tcp://11.22.33.44:8083"
    // let serverURI = "tcp://broker.emqx.io:1883"

    @TestCase
    func t1(): Unit {
        try {
            let mqttClient = MqttAsyncClient.build(serverURI, "Publish1")
            var options = MqttConnectOptions()
            options.setConnectionTimeout(Duration.second * 3)
            var connectToken = mqttClient.connect(options, "111", MyActionListener())

            connectToken.waitForCompletion()
            sleep(5 * Duration.second)
        } catch (e: MqttException) {
            @Assert(e.toString().contains("SocketTimeoutException: Failed to connect"), true)
        }
    }
}
class MyActionListener <: IMqttActionListener {
    public func onSuccess(asyncActionToken: IMqttToken): Unit {
        println("onSuccess")
    }
    public func onFailure(asyncActionToken: IMqttToken, e: Exception): Unit {
        @Assert(asyncActionToken.getException().toString().contains("SocketTimeoutException: Failed to connect"), true)
        println("onFailure")
    }
}