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
    let tcpServerURI = "tcp://11.22.33.44:8083"
    let wsServerURI = "ws://11.22.33.44:8083"
    let wssServerURI = "wss://11.22.33.44:8083"

    @TestCase
    func t1(): Unit {
        try {
            let mqttClient = MqttAsyncClient.build(tcpServerURI, "Publish1")
            var options = MqttConnectOptions()
            options.setConnectionTimeout(Duration.second * 3)
            var connectToken = mqttClient.connect(options, "111", TcpMyActionListener())

            connectToken.waitForCompletion()
            sleep(5 * Duration.second)
        } catch (e: MqttException) {
            @Assert(e.toString().contains("SocketTimeoutException: Failed to connect"), true)
        }
    }

    @TestCase
    func t2(): Unit {
        try {
            let mqttClient = MqttAsyncClient.build(wsServerURI, "Publish1")
            var options = MqttConnectOptions()
            // options.setConnectionTimeout(Duration.second * 3)
            var connectToken = mqttClient.connect(options, "111", WsMyActionListener())

            connectToken.waitForCompletion()
            sleep(5 * Duration.second)
        } catch (e: MqttException) {
            @Assert(e.toString().contains("Unable to connect to server"), true)
        }
    }

    @TestCase
    func t3(): Unit {
        try {
            let mqttClient = MqttAsyncClient.build(wssServerURI, "Publish1")
            var options = MqttConnectOptions()
            options.setConnectionTimeout(Duration.second * 4)
            var connectToken = mqttClient.connect(options, "111", WssMyActionListener())

            connectToken.waitForCompletion()
            sleep(5 * Duration.second)
        } catch (e: MqttException) {
            @Assert(e.toString().contains("Unable to connect to server"), true)
        }
    }
}
class TcpMyActionListener <: IMqttActionListener {
    public func onSuccess(asyncActionToken: IMqttToken): Unit {
        println("onSuccess")
    }
    public func onFailure(asyncActionToken: IMqttToken, e: Exception): Unit {
        @Assert(asyncActionToken.getException().toString().contains("SocketTimeoutException: Failed to connect"), true)
        println("tcpOnFailure")
    }
}

class WsMyActionListener <: IMqttActionListener {
    public func onSuccess(asyncActionToken: IMqttToken): Unit {
        println("onSuccess")
    }
    public func onFailure(asyncActionToken: IMqttToken, e: Exception): Unit {
        @Assert(e.toString().contains("Unable to connect to server"), true)
        println("wsOnFailure")
    }
}

class WssMyActionListener <: IMqttActionListener {
    public func onSuccess(asyncActionToken: IMqttToken): Unit {
        println("onSuccess")
    }
    public func onFailure(asyncActionToken: IMqttToken, e: Exception): Unit {
        @Assert(e.toString().contains("Unable to connect to server"), true)
        println("wssOnFailure")
    }
}