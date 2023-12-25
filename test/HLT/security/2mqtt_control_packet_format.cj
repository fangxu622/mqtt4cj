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
    tester.structure_of_an_mqtt_control_packet_2_1()
    tester.fixed_header_2_2()
    tester.variable_header_2_3()
    tester.payload_2_4()
	0
 
}

@Test
public class Tester {
    @TestCase
    func structure_of_an_mqtt_control_packet_2_1(): Unit { // mqtt控制包的结构
        let aArrays: Array<Byte> = [16, 32, 0, 4, 77, 81, 84, 84, 4, 2, 0, 30, 0, 20, 116, 101, 115, 116, 86, 101, 114, 121, 76,
        97, 114, 103, 101, 77, 101, 115, 115, 97, 103, 101]
        let mqttConnect2 = MqttWireMessage.createWireMessage(aArrays)

        let mqttConnect = MqttConnect("testVeryLargeMessage", 0, false, Duration.second * 30, None, None, None, None)
        println(mqttConnect.getHeader())
        println(mqttConnect.getPayload())
        // println(mqttConnect.getVariableHeader()) // [0, 0, 0, 30]

        // 固定头部，存在于所有MQTT控制包中
        // 可变头部，存在于一部分MQTT控制包中
        // 有效负载，存在于一部分MQTT控制包中

        @Assert(mqttConnect.getHeader(), mqttConnect2.getHeader()) // [16, 26, 0, 0, 0, 30]
        @Assert(mqttConnect.getPayload(), mqttConnect2.getPayload()) // [0, 20, 116, 101, 115, 116, 86, 101, 114, 121, 76, 97, 114, 103, 101, 77, 101, 115, 115, 97, 103, 101]
    }

    @TestCase
    func fixed_header_2_2(): Unit { // 固定报头
        let aArrays: Array<Byte> = [16, 32, 0, 4, 77, 81, 84, 84, 4, 2, 0, 30, 0, 20, 116, 101, 115, 116, 86, 101, 114, 121, 76,
        97, 114, 103, 101, 77, 101, 115, 115, 97, 103, 101]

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
    }

    @TestCase
    func variable_header_2_3(): Unit { // 可变报头
        let aArrays: Array<Byte> = [16, 32, 0, 4, 77, 81, 84, 84, 4, 2, 0, 30, 0, 20, 116, 101, 115, 116, 86, 101, 114, 121, 76,
        97, 114, 103, 101, 77, 101, 115, 115, 97, 103, 101]

        // 有些控制包有可变报头，位置在固定报头和负载之间

        // 可变报头需要十个字节 （以connect为例）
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


    }

    @TestCase
    func payload_2_4(): Unit { // 负载
        let aArrays: Array<Byte> = [16, 32, 0, 4, 77, 81, 84, 84, 4, 2, 0, 30, 0, 20, 116, 101, 115, 116, 86, 101, 114, 121, 76,
        97, 114, 103, 101, 77, 101, 115, 115, 97, 103, 101]

        let mqttConnect = MqttWireMessage.createWireMessage(aArrays)
        @Assert(mqttConnect.getPayload().toString(), "[0, 20, 116, 101, 115, 116, 86, 101, 114, 121, 76, 97, 114, 103, 101, 77, 101, 115, 115, 97, 103, 101]")

    }
}