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

let buf=Array<Byte>(100, item: 0)
main(): Int64 {
    let socket = TcpSocket("127.0.0.1",1234)
    socket.connect()

    socket.write([16, 15, 0, 4, 77, 81, 84, 84, 4, 2, 0, 60, 0, 3, 116, 99, 112])
    readFully(socket, buf[..4])

    socket.write([130, 6, 0, 5, 0, 1, 49, 0])
    readFully(socket, buf[..5])

    let msg1:Array<Byte> = [48]
    let msg2:Array<Byte> = [15]
    let msg3:Array<Byte> = [0, 1, 49, 72, 101, 108, 108, 111, 32, 87, 111, 114, 108, 100, 33]
    let max = AtomicInt64(1000000)
    while (max.fetchSub(1) > 0) {
        readFully(socket, buf[..1], msg: msg1)
        readFully(socket, buf[..1], msg: msg2)
        readFully(socket, buf[..15], msg: msg3)
    }
    println(max.load())
    0
}

func readFully(input:InputStream,buf:Array<Byte>,msg!:?Array<Byte>=None):Array<Byte>{
    var offset = 0
    while (offset<buf.size) {
        let len = input.read(buf[offset..])
        println("got ${buf[offset..offset+len]}")
        offset+=len
    }
    if(msg.isSome() && msg.getOrThrow() != buf){
        throw Exception("${msg} ${buf}")
    }
    return buf
}