// EXEC: cjc    %f
//// EXEC: ./main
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

func setupTcpServer(): UInt16 {
    let serverSocket = TcpServerSocket(bindAt: 0)
    serverSocket.bind()
    let tcpport = serverSocket.localAddress.port
    spawn {
        let bytes: Array<Byte> = [9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9]
        while (true) {
            try (client = serverSocket.accept()) {
                while (true) {
                    client.write(bytes)
                }
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }
    tcpport
}
main(): Int64 {
    let port = setupTcpServer()
    let socket = TcpSocket("127.0.0.1", port)
    socket.connect()
    println(socket.isClosed())

    let max = 500000000
    let count = AtomicInt64(0)
    let buf: Array<Byte> = [1]

    while (count.fetchAdd(1) < max) {
        let len = socket.read(buf)
        // println(buf)
        if (len == 1 && buf[0] != 9) {
            println("Exception: ${DateTime.now()} ${count.load()} ${buf} ${socket.isClosed()}")
        }
    }
    println(count.load())
    0
}
