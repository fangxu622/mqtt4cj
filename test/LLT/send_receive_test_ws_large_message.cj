// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from encoding import base64.*
from encoding import url.*
from encoding import hex.*
from net import http.*
from std import time.*
from std import sync.*
from std import collection.*
from std import io.*
from std import unittest.*
from std import unittest.testmacro.*
from std import socket.*

main() {

    let tester = Tester()
    tester.t1()
    tester.t2()
	0
 
}

@Test
public class Tester {

    @TestCase
    func t1(): Unit {
        let client = ClientBuilder().build()
        let u = URL.parse("ws://broker.emqx.io:8083/mqtt")
        let subProtocol = ArrayList<String>(["mqtt"])
        let headers = HttpHeaders()
        headers.add("test", "echo")
        // 2 完 成 WebSocket 握 手 ， 获 取 WebSocket 实 例
        let websocket: WebSocket
        let respHeaders: HttpHeaders
        (websocket, respHeaders) = WebSocket.upgradeFromClient(client, u, subProtocols: subProtocol, headers: headers)
        println("subProtocol: ${websocket.subProtocol}")

        client.close()

        // 写 CONNECT
        let buf: Array<Byte> = [16, 32, 0, 4, 77, 81, 84, 84, 4, 2, 0, 30, 0, 20, 116, 101, 115, 116, 86, 101, 114, 121, 76,
        97, 114, 103, 101, 77, 101, 115, 115, 97, 103, 101]
        let send1 = MqttWireMessage.createWireMessage(buf)
        println(send1.toString())

        websocket.write(WebSocketFrameType.BinaryWebFrame, buf)

        sleep(Duration.second * 2)
        // 读取 CONNACK
        var data = readData(websocket)
        let recive1 = MqttWireMessage.createWireMessage(data)
        println(recive1.toString())
        println("data1 size: ${data.size}")
        println(data)  // [32, 2, 0, 0]

        // 写 SUBSCRIBE
        let buf2: Array<Byte> = [130, 18, 0, 1, 0, 13, 105, 100, 95, 56, 57, 95, 54, 51, 54, 49, 48, 57, 49, 0]
        let send2 = MqttWireMessage.createWireMessage(buf2)
        println(send2.toString())
        
        websocket.write(WebSocketFrameType.BinaryWebFrame, buf2)

        sleep(Duration.second * 2)
        // 读取 SUBACK
        data = readData(websocket)
        let recive2 = MqttWireMessage.createWireMessage(data)
        println(recive2.toString())
        println("data2 size: ${data.size}")
        println(data)

        // 20个s
        // let buf3: Array<Byte> = [52, 37, 0, 13, 105, 100, 95, 56, 57, 95, 54, 51, 54, 49, 48, 57, 49, 0, 2, 115, 115, 115,
        // 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115]
        // 200个s
        // let buf3: Array<Byte> = [52, 217, 1, 0, 13, 105, 100, 95, 56, 57, 95, 54, 51, 54, 49, 48, 57, 49, 0, 2, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115]
        
        // 2000个s 写 publish
        let head: Array<Byte> = [52, 225, 15, 0, 13, 105, 100, 95, 56, 57, 95, 54, 51, 54, 49, 48, 57, 49, 0, 2]
        let paylod: Array<Byte> = Array<Byte>(2000, item: 115)
        var buf3: Array<Byte> = Array<Byte>(2020, item: 0)
        buf3[..head.size] = head
        buf3[head.size..] = paylod
        let send3 = MqttWireMessage.createWireMessage(buf3)
        println(send3.toString())
        websocket.write(WebSocketFrameType.BinaryWebFrame, buf3)

        sleep(Duration.second * 2)
        // 读取 PUBREC
        data = readData(websocket)
        let recive3 = MqttWireMessage.createWireMessage(data)
        println(recive3.toString())
        println("data3 size: ${data.size}")
        println(data)  // [80, 2, 0, 2]
        sleep(Duration.second * 2)

        // 读取 订阅后收到PUBLISH的内容
        data = readData(websocket)
        let recive4 = MqttWireMessage.createWireMessage(data)
        println(recive4.toString())
        println("data4 size: ${data.size}")
        
        // 通过发送 PUBREL 报文，客户端告知服务端已经准备好释放之前发布的消息，以便服务端可以将该消息从发布队列中移除
        let buf4: Array<Byte> = [98, 2, 0, 2]
        let send4 = MqttWireMessage.createWireMessage(buf4)
        println(send4.toString())
        websocket.write(WebSocketFrameType.BinaryWebFrame, buf4)

        sleep(Duration.second * 2)
        // 读取 PUBCOMP
        data = readData(websocket)
        let recive5 = MqttWireMessage.createWireMessage(data)
        println(recive5.toString())
        println("data5 size: ${data.size}")
        // println(data)  // [112, 2, 0, 2]
        println("last item: ${String.fromUtf8(data)}")

        // 发送 DISCONNECT
        let buf5: Array<Byte> = [224, 0]
        let send5 = MqttWireMessage.createWireMessage(buf5)
        println(send5.toString())
        websocket.write(WebSocketFrameType.BinaryWebFrame, buf5)
        // 关
        websocket.writeCloseFrame(status: 1000)
        let websocketFrame = websocket.read()
        println("close frame type: ${websocketFrame.frameType}") // CloseWebFrame
        println("close frame payload: ${websocketFrame.payload}") // 3, 232
        // 关 闭 底 层 连 接
        websocket.closeConn()
    }
    
    @TestCase
    func t2(): Unit {
        var flag = true
        try {
            let client = ClientBuilder().build()
            let u = URL.parse("ws://broker.emqx.io:8083/mqtt")
            let subProtocol = ArrayList<String>(["mqtt"])
            let headers = HttpHeaders()
            headers.add("test", "echo")
            // 2 完 成 WebSocket 握 手 ， 获 取 WebSocket 实 例
            let websocket: WebSocket
            let respHeaders: HttpHeaders
            (websocket, respHeaders) = WebSocket.upgradeFromClient(client, u, subProtocols: subProtocol, headers: headers)
            println("subProtocol: ${websocket.subProtocol}")

            client.close()

            // 写 connect
            let buf: Array<Byte> = [16, 32, 0, 4, 77, 81, 84, 84, 4, 2, 0, 30, 0, 20, 116, 101, 115, 116, 86, 101, 114, 121, 76,
            97, 114, 103, 101, 77, 101, 115, 115, 97, 103, 101]
            websocket.write(WebSocketFrameType.BinaryWebFrame, buf)

            sleep(Duration.second * 2)
            // 读取
            var data = readData(websocket)
            println("data1 size: ${data.size}")
            println(data)  // [32, 2, 0, 0]


            // 写 subscribe
            let buf2: Array<Byte> = [130, 18, 0, 1, 0, 13, 105, 100, 95, 56, 57, 95, 54, 51, 54, 49, 48, 57, 49, 0]
            websocket.write(WebSocketFrameType.BinaryWebFrame, buf2)

            sleep(Duration.second * 2)
            // 读取
            data = readData(websocket)
            println("data2 size: ${data.size}")
            println(data)  // [144, 3, 0, 1, 0]


            // 写 publish
            // 20个s
            // let buf3: Array<Byte> = [52, 37, 0, 13, 105, 100, 95, 56, 57, 95, 54, 51, 54, 49, 48, 57, 49, 0, 2, 115, 115, 115,
            // 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115]
            // 200个s
            // let buf3: Array<Byte> = [52, 217, 1, 0, 13, 105, 100, 95, 56, 57, 95, 54, 51, 54, 49, 48, 57, 49, 0, 2, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115]

            // 20971520个s
            let head: Array<Byte> = [52, 145, 128, 128, 10, 0, 13, 105, 100, 95, 56, 57, 95, 54, 51, 54, 49, 48, 57, 49, 0, 2]
            let paylod: Array<Byte> = Array<Byte>(20971520, item: 115)
            var buf3: Array<Byte> = Array<Byte>(20971542, item: 0)
            buf3[..head.size] = head
            buf3[head.size..] = paylod

            websocket.write(WebSocketFrameType.BinaryWebFrame, buf3)


            sleep(Duration.second * 2)
            // 读取
            data = readData(websocket)
            println("data3 size: ${data.size}")
            println(data)  // [80, 2, 0, 2]

            let buf4: Array<Byte> = [98, 2, 0, 2]
            websocket.write(WebSocketFrameType.BinaryWebFrame, buf4)

            sleep(Duration.second * 2)
            // 读取
            data = readData(websocket)
            println("data4 size: ${data.size}") // 37
            // println(data)  // [32, 2, 0, 0]
            
            let buf5: Array<Byte> = [224, 0]
            websocket.write(WebSocketFrameType.BinaryWebFrame, buf5)
            
            sleep(Duration.second * 2)
            // 读取
            data = readData(websocket)
            println("data5 size: ${data.size}")
            println(data)  // [112, 2, 0, 2]
            println("last item: ${String.fromUtf8(data)}")
            sleep(Duration.second * 1)
            // 关
            websocket.writeCloseFrame(status: 1000)
            sleep(Duration.second * 1)
            let websocketFrame = websocket.read()
            println("close frame type: ${websocketFrame.frameType}") // CloseWebFrame
            println("close frame payload: ${websocketFrame.payload}") // 3, 232
            // 关 闭 底 层 连 接
            websocket.closeConn()

        } catch (e: SocketException | WebSocketException) {
            flag = false
        }
        @Assert(flag, false)
    }
}

public func readData(websocket: WebSocket): Array<Byte> {
    let data = ArrayList<UInt8>()
    var frame = websocket.read()
    while (true) {
        match (frame.frameType) {
            case ContinuationWebFrame =>
                data.appendAll(frame.payload)
                if (frame.fin) {
                    break
                }
            case TextWebFrame | BinaryWebFrame =>
                if (!data.isEmpty()) {
                    throw Exception("invalid frame")
                }
                data.appendAll(frame.payload)
                if (frame.fin) {
                    break
                }

            case CloseWebFrame =>
                websocket.write(CloseWebFrame, frame.payload)
                break
            case PingWebFrame => websocket.writePongFrame(frame.payload)
            case _ => ()
        }
        frame = websocket.read()
    }
    return data.toArray()
}