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

let buf = Array<Byte>(1024, item: 0)

let connbytes: Array<UInt8> = {
     =>
    let bytes: Array<UInt8> = [16, 15, 0, 4, 77, 81, 84, 84, 4, 2, 0, 60, 0, 3, 116, 99, 112]
    bytes
}()
let connackbytes: Array<UInt8> = [32, 2, 0, 0]

let subbytes: Array<UInt8> = {
     =>
    let sub = MqttSubscribe(["1"], [0])
    sub.setMessageId(1)
    sub.getHeader() |> concat(sub.getPayload()) |> collectArray
    let bytes: Array<UInt8> = [130, 6, 0, 5, 0, 1, 49, 0]
    bytes
}()
let subackbytes: Array<UInt8> = [144, 3, 0, 1, 0]

let msg = {=>
    let msg = MqttMessage(b"Hello World!")
    msg.setQos(0)
    msg
}()
let msgbytes = {
     =>
    let pub = MqttPublish("1", msg)
    pub.getHeader() |> concat(pub.getPayload()) |> collectArray
}()
let msgbuf = Array<Byte>(msgbytes.size, item: 0)

func read(client: TcpSocket, size: Int64): MqttWireMessage {
    let len = client.read(buf[..size])
    var bytes = buf[..size]
    MqttWireMessage.createWireMessage(bytes)
}
func setupTcpServer(): UInt16 {
    let serverSocket = TcpServerSocket(bindAt: 1234)
    serverSocket.bind()
    let tcpport = serverSocket.localAddress.port
    spawn {
        while (true) {
            try (client = serverSocket.accept()) {
                var got = read(client, connbytes.size)
                if (got is MqttConnect) {
                    client.write(connackbytes)
                } else {
                    throw Exception("need conn")
                }

                got = read(client, subbytes.size)
                if (got is MqttSubscribe) {
                    client.write(subackbytes)
                    while (true) {
                        client.write(msgbytes)
                    }
                } else {
                    throw Exception("need sub")
                }
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }
    tcpport
}

main(): Int64 {
    println("${msgbytes.size} ${msgbytes}")
    setupTcpServer()
    // let socket = TcpSocket("127.0.0.1", 1234)
    // socket.connect()

    // socket.write(connbytes)
    // socket.read(buf[..4])

    // socket.write(subbytes)
    // socket.read(buf[..5])

    // while (true) {
    //     let len = socket.read(msgbuf)
    //     if (len > 0) {
    //         println("read msg ${len}")
    //     }
    // }

    sleep(Duration.day)
    0
}
