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
from std import format.*

main(): Int64 {

    let tester = Tester()
    tester.connect_test()
    tester.connack_test()
    tester.publish_test()
    tester.puback_test()
    tester.pubrec_test()
    tester.pubrel_test()
    tester.pubcomp_test()
    tester.subscribe_test()
    tester.suback_test()
    tester.unsubscribe_test()
    tester.unsuback_test()
    tester.pingreq_test()
    tester.pingresp_test()
    tester.disconnect_test()
	0

}

@Test
public class Tester {
    @TestCase
    func connect_test(): Unit { // mqtt控制包 - 连接
        let aArrays: Array<Byte> = [16, 32, 0, 4, 77, 81, 84, 84, 4, 2, 0, 30, 0, 20, 116, 101, 115, 116, 86, 101, 114, 121, 76,
        97, 114, 103, 101, 77, 101, 115, 115, 97, 103, 101]
        let mqttConnect2 = MqttWireMessage.createWireMessage(aArrays)

        let mqttConnect = MqttConnect("testVeryLargeMessage", 0, false, Duration.second * 30, None, None, None, None)
        println(mqttConnect.getHeader())
        println(mqttConnect.getPayload())
        // println(mqttConnect.getVariableHeader()) // [0, 0, 0, 30]

        @Assert(mqttConnect.getHeader(), mqttConnect2.getHeader()) // [16, 26, 0, 0, 0, 30]
        @Assert(mqttConnect.getPayload(), mqttConnect2.getPayload()) // [0, 20, 116, 101, 115, 116, 86, 101, 114, 121, 76, 97, 114, 103, 101, 77, 101, 115, 115, 97, 103, 101]
    
        let firstByte = aArrays[0].format("b") // 16 = 0001 0000
        // 固定报头占两个字节 
        // 按照规则 7-4为报文类型 1为CONNECT
        // 按照规则 3-0为标志Flags CONNECT 为 0000
        // 按照规则 第二个字节开始显示剩余字节数，32
        let packType = aArrays[0] >> 4
        let flags = aArrays[0] & 0x0F
        @Assert(packType, 1)
        @Assert(flags, 0)
        @Assert(aArrays[1], 32)

        // 可变报头需要十个字节
        // 0, 4, 77, 81, 84, 84, 4, 2, 0, 30

        // byte1-6表示协议名
        // 第一个字节（MSB）为字符串长度最高有效字节数
        // 第二个字节（LSB）为字符串长度最低有效字节数
        // 后四个字节是 "MQTT"  [77, 81, 84, 84]
        @Assert(aArrays[2], 0)
        @Assert(aArrays[3], 4)
        @Assert(aArrays[4..8].toString(), "[77, 81, 84, 84]")

        // 第七个字节是协议级别 固定 0x04 （表示v3.1.1）
        @Assert(aArrays[8], 4)
        
        // 第八个字节
        // ------------
        let conoption = aArrays[9].format("b") // 0000 0010
        // 第0位为保留位 固定为0
        let reserved = aArrays[9] & 0x1
        @Assert(reserved, 0)

        // 第1位为会话清理标志， 1表示每次建立连接，要求服务端重新开启会话；0则表示服务端会话持久化
        // 例子设置的是 cleanSession == false 
        let cleanSession = (aArrays[9] >> 1) & 0x1
        @Assert(cleanSession, 1)

        // 第2位是遗嘱标志位，1表示启用遗嘱功能，0则表示关闭遗嘱功能
        // 启用时，连接标志中的Will Qos（第3、4位），Will Retain （第5位）会被使用,有效载荷中必须包含 遗嘱topic（Will Topic）、遗嘱消息（Will Message）字段
        // 未启用时，连接标志中的Will Qos（第3、4位），Will Retain （第5位）必须为0
        // 例子设置的是 关闭 
        let will = (aArrays[9] >> 2) & 0x1
        @Assert(will, 0)
        @Assert((aArrays[9] >> 3) & 0x1, 0)
        @Assert((aArrays[9] >> 4) & 0x1, 0)
        @Assert((aArrays[9] >> 5) & 0x1, 0)

        // 第6位为密码标志位，1表示启用密码，有效载荷中必须包含密码字段；0表示不启用密码，有效载荷中不能包含密码字段。
        @Assert((aArrays[9] >> 6) & 0x1, 0)

        // 第7位为用户名标志位，1表示启用用户名，有效载荷中必须包含用户名字段；0表示不启用用户名，有效载荷中不能包含用户名字段。
        // 如果不启用用户名时，密码也不能启用
        @Assert((aArrays[9] >> 7) & 0x1, 0)
        // ------------

        // 第九个字节 第十个字节以MSB+LSB表示心跳间隔，单位为秒
        @Assert(aArrays[10], 0)
        @Assert(aArrays[11], 30) // keepAlive = Duration.second * 30

        // 负载
        // [0, 20, 116, 101, 115, 116, 86, 101, 114, 121, 76, 97, 114, 103, 101, 77, 101, 115, 115, 97, 103, 101]
        // CONNECT报文的有效载荷（payload）包含一个或多个以长度为前缀的字段，可变报头中的标志决定是否包含这些字段。
        // 如果包含的话，必须按这个顺序出现：客户端标识符，遗嘱主题，遗嘱消息，用户名，密码。
        // 需要注意的是每一个字段的拼接方式都遵循 MSB+LSB+Content的格式。 
        // 即在字段内容前拼入两个字节表示的大端序bit int来表示字段的长度，Content内容必须是UTF-8格式

        // 前两个字节代表长度
        let high = UInt16(aArrays[12]) << 8
        let length = high | UInt16(aArrays[13])
        @Assert(length, 20)

        // 根据例子 负载内容为客户端标识符
        let clientArrays: Array<Byte> = "testVeryLargeMessage".toArray()
        @Assert(clientArrays, aArrays[14..])
    }

    @TestCase
    func connack_test(): Unit { // mqtt控制包 - connack
        let aArrays: Array<Byte> = [32, 2, 0, 0]

        // 固定报头占两个字节 
        // 32, 2
        // 第一个字节是报文类型和保留位第二个是剩余长度
        let packType = aArrays[0] >> 4
        let flags = aArrays[0] & 0x0F
        @Assert(packType, 2)
        @Assert(flags, 0)
        @Assert(aArrays[1], 2)
    
        // 可变报头
        // 第1个字节是 连接确认标志 
        @Assert(aArrays[2], 0)

        // 第2个字节为连接返回码 连接接受是 0x00
        @Assert(aArrays[3], 0)

        // 负载为空
    }

    @TestCase
    func publish_test(): Unit { // mqtt控制包 - publish
        let aArrays: Array<Byte> = [52, 37, 0, 13, 105, 100, 95, 56, 57, 95, 54, 51, 54, 49, 48, 57, 49, 0, 2, 115, 115, 115,
        115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115]

        let send3 = MqttWireMessage.createWireMessage(aArrays)
        println(send3.getHeader())
        println(send3.getPayload())

        // 固定报头占两个字节
        // 52, 37
        // 第一个字节是报文类型和保留位第二个是剩余长度
        let packType = aArrays[0] >> 4 // 0011
        let flags = aArrays[0] & 0x0F
        let s = flags.format("b") // 0000 0100
        println(s)
        @Assert(packType, 3)
        @Assert(s, "100") // 0100 中间的10 代表 qos = 2
        @Assert(aArrays[1], 37)
        // 可变报头
        // 0, 13, 105, 100, 95, 56, 57, 95, 54, 51, 54, 49, 48, 57, 49, 0, 2
        // 可变报头按顺序包含主题名和报文标识符
        // 主题名：拼接方式均为 MSB+LSB+Content，主题名不能包含通配符

        let clientArrays: Array<Byte> = "id_89_6361091".toArray() // [105, 100, 95, 56, 57, 95, 54, 51, 54, 49, 48, 57, 49]
        @Assert(aArrays[4..17], clientArrays)

        // 可变报头最后两个是报文标识符
        let high = UInt16(aArrays[17]) << 8
        let length = high | UInt16(aArrays[18])
        @Assert(length, 2)

        // 负载
        // 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115, 115

        let clientArrays2: Array<Byte> = "ssssssssssssssssssss".toArray() // 20个s
        @Assert(clientArrays2, aArrays[19..])
    }

    @TestCase
    func puback_test(): Unit { // mqtt控制包 - puback
        // PUBACK报文是对QoS 1等级的PUBLISH报文的响应。
        let aArrays: Array<Byte> = [64, 2, 0, 1]

        // 固定报头占两个字节
        // 第一个字节是报文类型和保留位第二个是剩余长度
        let packType = aArrays[0] >> 4
        let flags = aArrays[0] & 0x0F
        @Assert(packType, 4)
        @Assert(flags, 0)
        @Assert(aArrays[1], 2)

        // 可变报头最后两个是报文标识符
        let high = UInt16(aArrays[2]) << 8
        let length = high | UInt16(aArrays[3])
        @Assert(length, 1)

        // 负载
    }

    @TestCase
    func pubrec_test(): Unit { // mqtt控制包 - pubrec
        let aArrays: Array<Byte> = [80, 2, 0, 2]

        // PUBREC报文是对QoS等级2的PUBLISH报文的响应。它是QoS 2等级协议交换的第二个报文

        // 固定报头占两个字节
        // 第一个字节是报文类型和保留位第二个是剩余长度
        let packType = aArrays[0] >> 4
        let flags = aArrays[0] & 0x0F
        @Assert(packType, 5)
        @Assert(flags, 0)
        @Assert(aArrays[1], 2)
    
        // 可变报头
        // 可变报头包含等待确认的PUBLISH报文的报文标识符。
        let high = UInt16(aArrays[2]) << 8
        let length = high | UInt16(aArrays[3])
        @Assert(length, 2)

        // 负载为空
    }

    @TestCase
    func pubrel_test(): Unit { // mqtt控制包 - pubrel
        let aArrays: Array<Byte> = [98, 2, 0, 2]

        // PUBREL报文是对PUBREC报文的响应。它是QoS 2等级协议交换的第三个报文。
        // 固定报头占两个字节
        // 第一个字节是报文类型和保留位 第二个是剩余长度
        let packType = aArrays[0] >> 4
        let flags = aArrays[0] & 0x0F
        @Assert(packType, 6)
        @Assert(flags, 2)
        @Assert(aArrays[1], 2)
    
        // 可变报头
        // 可变报头包含与等待确认的PUBREC报文相同的报文标识符
        let high = UInt16(aArrays[2]) << 8
        let length = high | UInt16(aArrays[3])
        @Assert(length, 2)

        // 负载为空
    }

    @TestCase
    func pubcomp_test(): Unit { // mqtt控制包 - pubrel
        let aArrays: Array<Byte> = [112, 2, 0, 2]

        // PUBCOMP报文是对PUBREL报文的响应。它是QoS 2等级协议交换的第四个也是最后一个报文。
        // 固定报头占两个字节
        // 第一个字节是报文类型和保留位 第二个是剩余长度
        let packType = aArrays[0] >> 4
        let flags = aArrays[0] & 0x0F
        @Assert(packType, 7)
        @Assert(flags, 0)
        @Assert(aArrays[1], 2)
    
        // 可变报头
        // 可变报头包含与等待确认的PUBREL报文相同的报文标识符。
        let high = UInt16(aArrays[2]) << 8
        let length = high | UInt16(aArrays[3])
        @Assert(length, 2)

        // 负载为空
    }

    @TestCase
    func subscribe_test(): Unit { // mqtt控制包 - SUBSCRIBE
        let aArrays: Array<Byte> = [130, 18, 0, 1, 0, 13, 105, 100, 95, 56, 57, 95, 54, 51, 54, 49, 48, 57, 49, 0]

        // 客户端向服务端发送SUBSCRIBE报文用于创建一个或多个订阅
        // 固定报头占两个字节
        // 第一个字节是报文类型和保留位 第二个是剩余长度
        let packType = aArrays[0] >> 4
        let flags = aArrays[0] & 0x0F
        @Assert(packType, 8)
        @Assert(flags, 2)
        @Assert(aArrays[1], 18)

        let send2 = MqttWireMessage.createWireMessage(aArrays)
        println(send2.toString())
        println(send2.getPayload())

        // 可变报头
        // 可变报头仅有报文标识符。
        let high = UInt16(aArrays[2]) << 8
        let length = high | UInt16(aArrays[3])
        @Assert(length, 1)

        // 负载
        // MSB+LSB+Content+Qos
        // [0, 13, 105, 100, 95, 56, 57, 95, 54, 51, 54, 49, 48, 57, 49, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

        let clientArrays: Array<Byte> = "id_89_6361091".toArray() // [105, 100, 95, 56, 57, 95, 54, 51, 54, 49, 48, 57, 49]
        @Assert(aArrays[6..19], clientArrays)

        // Qos 0
        @Assert(aArrays[aArrays.size-1..].toString(), "[0]")
    }

    @TestCase
    func suback_test(): Unit { // mqtt控制包 - SUBACK
        // 服务端发送SUBACK报文给客户端，用于确认它已收到并且正在处理SUBSCRIBE报文。
        // [144, 3, 0, 1, 0]
        let aArrays: Array<Byte> = [144, 3, 0, 1, 0]
        // 固定报头占两个字节
        // 第一个字节是报文类型和保留位 第二个是剩余长度
        let packType = aArrays[0] >> 4
        let flags = aArrays[0] & 0x0F
        @Assert(packType, 9)
        @Assert(flags, 0)
        @Assert(aArrays[1], 3)

        // 可变报头
        // 可变报头包含等待确认的SUBSCRIBE报文的报文标识符 格式为 MSB+LSB
        let high = UInt16(aArrays[2]) << 8
        let length = high | UInt16(aArrays[3])
        @Assert(length, 1)

        // 负载
        // 有效载荷包含一个返回码清单。
        // 每个返回码对应等待确认的SUBSCRIBE报文中的一个主题过滤器。
        // 返回码的顺序必须和SUBSCRIBE报文中主题过滤器的顺序相同

        // 允许的返回码值：
        // 0x00 - 最大QoS 0
        // 0x01 - 成功 – 最大QoS 1
        // 0x02 - 成功 – 最大 QoS 2
        // 0x80 - Failure 失败
        @Assert(aArrays[aArrays.size-1..].toString(), "[0]")
    }

    @TestCase
    func unsubscribe_test(): Unit { // mqtt控制包 - UNSUBSCRIBE
    
        let aArrays: Array<Byte> = [162, 2, 0, 1]
        // 固定报头占两个字节
        // 第一个字节是报文类型和保留位 第二个是剩余长度
        let packType = aArrays[0] >> 4
        let flags = aArrays[0] & 0x0F
        @Assert(packType, 10)
        @Assert(flags, 2)
        @Assert(aArrays[1], 2)

        // 可变报头
        // 可变报头仅有报文标识符 格式为 MSB+LSB 
        let high = UInt16(aArrays[2]) << 8
        let length = high | UInt16(aArrays[3])
        @Assert(length, 1)

        // 负载
    }

    @TestCase
    func unsuback_test(): Unit { // mqtt控制包 - unsuback
        // 服务端发送UNSUBACK报文给客户端用于确认收到UNSUBSCRIBE报文。

        let aArrays: Array<Byte> = [176, 2, 0, 1]
        // 固定报头占两个字节
        // 第一个字节是报文类型和保留位 第二个是剩余长度
        let packType = aArrays[0] >> 4
        let flags = aArrays[0] & 0x0F
        @Assert(packType, 11)
        @Assert(flags, 0)
        @Assert(aArrays[1], 2)

        // 可变报头
        // 可变报头仅有报文标识符 格式为 MSB+LSB 
        let high = UInt16(aArrays[2]) << 8
        let length = high | UInt16(aArrays[3])
        @Assert(length, 1)

        // 负载
    }

    @TestCase
    func pingreq_test(): Unit { // mqtt控制包 - pingreq
        // 客户端发送PINGREQ报文给服务端的心跳包

        let aArrays: Array<Byte> = [192, 0]
        // 固定报头占两个字节
        // 第一个字节是报文类型和保留位 第二个是剩余长度
        let packType = aArrays[0] >> 4
        let flags = aArrays[0] & 0x0F
        @Assert(packType, 12)
        @Assert(flags, 0)
        @Assert(aArrays[1], 0)

        // 可变报头
        // 负载
    }

    @TestCase
    func pingresp_test(): Unit { // mqtt控制包 - pingresp
        // 服务端发送给客户端的心跳包 作为pingreq的回应 代表正常连接

        let aArrays: Array<Byte> = [208, 0]
        // 固定报头占两个字节
        // 第一个字节是报文类型和保留位 第二个是剩余长度
        let packType = aArrays[0] >> 4
        let flags = aArrays[0] & 0x0F
        @Assert(packType, 13)
        @Assert(flags, 0)
        @Assert(aArrays[1], 0)

        // 可变报头
        // 负载
    }

    @TestCase
    func disconnect_test(): Unit { // mqtt控制包 - DISCONNECT
        // DISCONNECT报文是客户端发给服务端的最后一个控制报文。表示客户端正常断开连接

        let aArrays: Array<Byte> = [224, 0]
        // 固定报头占两个字节
        // 第一个字节是报文类型和保留位 第二个是剩余长度
        let packType = aArrays[0] >> 4
        let flags = aArrays[0] & 0x0F
        @Assert(packType, 14)
        @Assert(flags, 0)
        @Assert(aArrays[1], 0)

        // 可变报头
        // 负载
    }
}