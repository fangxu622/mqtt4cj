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

var tcpport = 0u16
var tlsport = 0u16
var wsport = 0u16
var wssport = 0u16
let buf = Array<Byte>(1024, item: 0)
let (certificate, privateKey) = {
     =>
    let certPem = String.fromUtf8(File("./selfsign.crt", OpenOption.Open(true, false)).readToEnd())
    let certificate = X509Certificate.decodeFromPem(certPem)
    let keyPem = String.fromUtf8(File("./private.pem", OpenOption.Open(true, false)).readToEnd())
    let privateKey = PrivateKey.decodeFromPem(keyPem, password: "12345678")
    (certificate, privateKey)
}()
let tlsClientConfig = {
     =>
    var cfg = TlsClientConfig()
    cfg.verifyMode = TrustAll
    cfg.verifyMode = CustomCA(certificate)
    cfg
}()
let tlsServerConfig = {
     =>
    var cfg = TlsServerConfig(certificate, privateKey)
    cfg.verifyMode = TrustAll
    cfg.verifyMode = CustomCA(certificate)
    cfg
}()
let url = URL.parse("schema://asd")
let illegalurl = URL.parse("schema://asd/")

func setupTcpServer() {
    let serverSocket = TcpServerSocket(bindAt: 0)
    serverSocket.bind()
    tcpport = serverSocket.localAddress.port
    spawn {
        while (true) {
            try (client = serverSocket.accept()) {
                let size = client.read(buf)
                client.write("TcpServer got ${size} bytes: ${String.fromUtf8(buf[..size])}".toArray())
            }
        }
    }
}

func setupTlsServer() {
    let serverSocket = TcpServerSocket(bindAt: 0)
    serverSocket.bind()
    tlsport = serverSocket.localAddress.port
    spawn {
        while (true) {
            try (client = serverSocket.accept()) {
                try (tls = TlsSocket.server(client, serverConfig: tlsServerConfig)) {
                    tls.handshake()
                    let size = tls.read(buf)
                    tls.write("TlsServer got ${size} bytes: ${String.fromUtf8(buf[..size])}".toArray())
                }
            }
        }
    }
}

func handlerWs(ctx: HttpContext): Unit {
    let websocketServer = WebSocket.upgradeFromServer(
        ctx,
        subProtocols: ArrayList<String>(["foo", "bar", "foo1", "mqtt1"]),
        userFunc: {
            request: HttpRequest =>
            let headers = HttpHeaders()
            headers.set("k1", "v1")
            headers
        }
    )
    while (true) {
        let frame = websocketServer.read()
        match (frame.frameType) {
            case CloseWebFrame =>
                websocketServer.write(CloseWebFrame, frame.payload)
                break
            case t =>
                let str = try {
                    String.fromUtf8(frame.payload)
                } catch (_) {
                    frame.payload.toString()
                }
                // println("got ${frame.frameType} ${str}")
                websocketServer.write(BinaryWebFrame, "${ctx.request.url.path} got ${t}: ${str}".toArray())
        }
    }
    websocketServer.closeConn()
}

func setupWsServer() {
    let server = ServerBuilder().addr("127.0.0.1").port(0).build()
    server.distributor.register("/ws", handlerWs)
    spawn {server.serve()}
    sleep(Duration.second)
    wsport = server.port
}

func setupWssServer() {
    let server = ServerBuilder().addr("127.0.0.1").port(0).tlsConfig(tlsServerConfig).build()
    server.distributor.register("/wss", handlerWs)
    spawn {server.serve()}
    sleep(Duration.second)
    wssport = server.port
}
