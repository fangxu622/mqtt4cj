// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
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

main(): Int64 {
    let tester = Tester()
    tester.execute()
    tester.printResult()
    0
}

@Test
public class Tester {
    @TestCase
    func t1(): Unit {
        this.asd(classc: c1(123))
    }
    func asd(classc!: c1 = c1(222)): Unit {
    }
    @TestCase
    func t2(): Unit {
        var tlsConfig = TlsClientConfig()
        tlsConfig.verifyMode = TrustAll
        let TcpSocketConnector = {
            authority: String =>
            let socket = TcpSocket("www.baidu.com", 443)
            socket.connect()
            return socket
        }
        let client = ClientBuilder().tlsConfig(tlsConfig).connector(TcpSocketConnector).build()

        let response = client.get("https://www.baidu.com")
        println(response)
    }
    @TestCase
    func t3(): Unit {
        let brokerUri = URL.parse("http://asd")
        println(brokerUri.path)
        println(brokerUri.rawPath)
        let port: UInt16 = try {
            UInt16.parse(brokerUri.port)
        } catch (_) {
            1883
        }
        println(port)
    }
}
class c1 {
    init(i: Int64) {
        println(i)
    }
}
