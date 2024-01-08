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
    let tester = fix_I8RSH6()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class fix_I8RSH6 {
    let className = "SendReceiveTest"
    let serverURI_tcp = "tcp://broker.emqx.io:1883"
    
    @TestCase
    public func testQos(): Unit {
        var methodName: String = "testStoringstate"
        var mqttClient: ?MqttClient = None
        try {
            mqttClient = MqttClient(serverURI_tcp, methodName)
            var mqttClient = mqttClient.getOrThrow()
            var topicNames: Array<String> = ["testCleanStart_tcp /Topic"]
            var payload: Array<Byte> = ("Message payload " + className + "." + methodName + " First").toArray()
            var mqttTopic: MqttTopic = mqttClient.getTopic(topicNames[0])
            mqttTopic.publish(payload, -1, false)
        } catch (e: Exception) {
            @Assert(true, e.toString().contains("invalid qos"))
        }
    }
}
