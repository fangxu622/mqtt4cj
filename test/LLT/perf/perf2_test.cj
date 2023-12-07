// EXEC: cjc %import-path %L %l %f
//// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from crypto import x509.*
from encoding import base64.*
from encoding import url.*
from encoding import hex.*
from net import http.*
from net import tls.*
from std import collection.*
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
from std import time.*
from std import unicode.*
from std import unittest.*
from std import unittest.testmacro.*
from std import runtime.*
from std import log.*
from std import console.*
from std import random.*
from std import os.*
from std import os.process.*

let max = 1000000
var counter = SyncCounter(max)
class MsgListener <: IMqttMessageListener {
    public func messageArrived(topic: String, msg: MqttMessage): Unit {
        counter.dec()
        // if(counter.count>0 && counter.count % 100000==0){
        //     println("got ${counter.count}")
        // }
        // Process.current.exit(0)
    }
}
@Test
class Tester {
    @TestCase
    @Bench
    func t1(): Unit {
        let client = MqttClient("tcp://127.0.0.1:1234", "tcp", MemoryPersistence())
        client.connect()

        counter = SyncCounter(max)
        let start = DateTime.now()

        client.subscribe("1", 0, MsgListener())

        // while (counter.count != 0) {
        //     counter.waitUntilZero(timeout:Duration.minute)
        //     println("got ${counter.count} ${Duration.since(start)}")
        // }
        // let count = AtomicInt64(0)
        // while (count.fetchAdd(1) < max && counter.count > 0 && client.isConnected()) {
        //     counter.waitUntilZero(timeout: Duration.second * 10)
        //     println("${DateTime.now()} got ${max-counter.count} ${Duration.since(start)} ")
        // }
        counter.waitUntilZero()
        println("${DateTime.now()} got ${max-counter.count} ${Duration.since(start)} ${client.isConnected()}")

        client.disconnectForcibly()
    }
}

main(): Int64 {
    Process.current.atExit { => println("got ${max-counter.count}")}
    let tester = Tester()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}
