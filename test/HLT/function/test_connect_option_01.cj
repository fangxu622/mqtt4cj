// 3rd_party_lib:mqtt4cj/build/mqtt4cj
// 3rd_party_lib_ohos:mqtt4cj/build/aarch64-linux-ohos/release/mqtt4cj
from mqtt4cj import mqttv3.*
from std import fs.*
from std import io.*
from std import socket.*
from net import tls.*
from std import collection.HashMap
from std import time.{Duration, DateTime}

@Test
public class TestConnectOption {
    @TestCase
    public func test01(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.getPassword()
        @Assert(res.isNone(), true) //None
    }

    @TestCase
    public func test02(): Unit {
        var conn = MqttConnectOptions()
        var userpass = Array<Rune>(['f', 'a', 'k', 'e', 'r'])
        conn.setPassword(userpass)
        var res = conn.getPassword()
        @Assert(res.isNone(), false)
        @Assert(res.getOrThrow(),userpass)
    }

    @TestCase
    public func test03(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.getUserName()
        @Assert(res.isNone(), true) //None
    }

    @TestCase
    public func test04(): Unit {
        var conn = MqttConnectOptions()
        var username = "faker"
        conn.setUserName(username)
        var res = conn.getUserName()
        @Assert(res.isNone(), false)
        @Assert(res.getOrThrow(),username)
    }

    @TestCase
    public func test05(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.getMaxReconnectDelay()
        @Assert(res, Duration.millisecond * 128000) //default duration
    }

    @TestCase
    public func test06(): Unit {
        var conn = MqttConnectOptions()
        var duration = Duration.millisecond * 1
        conn.setMaxReconnectDelay(duration)
        var res = conn.getMaxReconnectDelay()
        @Assert(res,duration)
    }

    @TestCase
    public func test07(): Unit {
        var conn = MqttConnectOptions()
        var mp = MemoryPersistence()
        mp.open("", "")
        var comm = ClientComms.build(
            MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
            mp,
            TimerPingSender(),
            SystemHighResolutionTimer()
        )
        var topic = MqttTopic("top", comm)
        var res = conn.setWill(topic, [2, 2, 0, 0], 1, false)
    }

    @TestCase
    public func test08(): Unit {
        var conn = MqttConnectOptions()
        var topic = "xiaohu"
        var res = conn.setWill(topic, [2, 2, 0, 0], 1, false)
    }

    @TestCase
    public func test09(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.getKeepAliveInterval()
        @Assert(res, Duration.second * 60) //default duration
    }

    @TestCase
    public func test10(): Unit {
        var conn = MqttConnectOptions()
        var duration = Duration.millisecond * 1
        conn.setKeepAliveInterval(duration)
        var res = conn.getKeepAliveInterval()
        @Assert(res, duration)
    }

    @TestCase
    public func test11(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.getMqttVersion()
        @Assert(res, 0) //default 0
    }
    
    @TestCase
    public func test12(): Unit {
        var flag = false
        var conn = MqttConnectOptions()
        try {
            conn.setMqttVersion(99) //incorrect version
        } catch (e: IllegalArgumentException) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test13(): Unit {
        var flag = true
        var conn = MqttConnectOptions()
        try {
            conn.setMqttVersion(3) // normal version
        } catch (e: IllegalArgumentException) {
            flag = false
        }
        @Assert(flag, true)
        var res = conn.getMqttVersion()
        @Assert(res, 3) //default 0
    }

    @TestCase
    public func test14(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.getMaxInflight()
        @Assert(res, 10) //default MaxInflight
    }

    @TestCase
    public func test15(): Unit {
        var flag = false
        var conn = MqttConnectOptions()
        try {
            conn.setMaxInflight(-10) //incorrect version < 0
        } catch (e: IllegalArgumentException) {
            flag = true
        }
        @Assert(flag, true)
    }

    @TestCase
    public func test16(): Unit {
        var flag = true
        var conn = MqttConnectOptions()
        try {
            conn.setMaxInflight(100) //incorrect version < 0
        } catch (e: IllegalArgumentException) {
            flag = false
        }
        @Assert(flag, true)
        var res = conn.getMaxInflight()
        @Assert(res, 100)
    }

    @TestCase
    public func test17(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.getConnectionTimeout()
        @Assert(res, Duration.second * 30) //default duration
    }

    @TestCase
    public func test18(): Unit {
        var conn = MqttConnectOptions()
        var duration = Duration.millisecond * 1
        conn.setConnectionTimeout(duration)
        var res = conn.getConnectionTimeout()
        @Assert(res,duration)
    }

    @TestCase
    public func test19(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.getSocketFactory()
        @Assert(res.isNone(), true) //default Null
    }

    @TestCase
    public func test20(): Unit {
        var conn = MqttConnectOptions()
        var socketFactory = {a: String => TcpSocket("127.0.0.1", 0)}
        conn.setSocketFactory(socketFactory)
        var res = conn.getSocketFactory()
        @Assert(res.isSome(), true)
    }

    @TestCase
    public func test21(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.getTlsClientConfig()
        @Assert(res.isNone(), true) //default Null
    }

    @TestCase
    public func test22(): Unit {
        var conn = MqttConnectOptions()
        var tlsClientConfig = TlsClientConfig()
        conn.setTlsClientConfig(tlsClientConfig)
        var res = conn.getTlsClientConfig()
        @Assert(res.isSome(), true)
    }

    @TestCase
    public func test23(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.getWillDestination()
        @Assert(res.isNone(), true) //default Null
    }

    @TestCase
    public func test24(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.getWillMessage()
        @Assert(res.isNone(), true) //default Null
    }

    @TestCase
    public func test25(): Unit {
        var conn = MqttConnectOptions()
        conn.setWill("topic", [2, 2, 0, 0], 1, false)
        var res = conn.getWillDestination().getOrThrow()
        @Assert(res, "topic")
    }

    @TestCase
    public func test26(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.isCleanSession()
        @Assert(res, true) //default true
    }

    @TestCase
    public func test27(): Unit {
        var conn = MqttConnectOptions()
        conn.setCleanSession(false)
        var res = conn.isCleanSession()
        @Assert(res, false)
    }

    @TestCase
    public func test28(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.getServerURIs()
        @Assert(res.isNone(), true) //default null
    }

    @TestCase
    public func test29(): Unit {
        var conn = MqttConnectOptions()
        var flag = false
        var serverURIs: Array<String> = ["https://gitee.com/HW-PLLab"]
        try {
            conn.setServerURIs(serverURIs)
        } catch (e: IllegalArgumentException) {
            flag = true
        }
        @Assert(flag, true) //default null
    }

    @TestCase
    public func test30(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.isAutomaticReconnect()
        @Assert(res, false) //default false
    }

    @TestCase
    public func test31(): Unit {
        var conn = MqttConnectOptions()
        conn.setAutomaticReconnect(true)
        var res = conn.isAutomaticReconnect()
        @Assert(res, true)
    }

    @TestCase
    public func test32(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.isSkipPortDuringHandshake()
        @Assert(res, false) //default false
    }

    @TestCase
    public func test33(): Unit {
        var conn = MqttConnectOptions()
        conn.setSkipPortDuringHandshake(true)
        var res = conn.isSkipPortDuringHandshake()
        @Assert(res, true)
    }

    @TestCase
    public func test34(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.getCustomWebSocketHeaders()
        @Assert(res.isNone(), true) //default null
    }

    @TestCase
    public func test35(): Unit {
        var conn = MqttConnectOptions()
        var props = HashMap<String, String>()
        conn.setCustomWebSocketHeaders(props)
        var res = conn.getCustomWebSocketHeaders()
        @Assert(res.isSome(), true)
    }

    @TestCase
    public func test36(): Unit {
        var conn = MqttConnectOptions()
        var res = conn.toString()
        @Assert(res, "Connection options")
    }

    @TestCase
    public func test37(): Unit {
        var conn = MqttConnectOptions()
        var map = conn.getDebug() //null getSocketFactory and null getTlsClientConfig
        var val1: ToString = map.get("SocketFactory").getOrThrow()
        @Assert(val1.toString(), "None")
        var val2: ToString = map.get("TlsClientConfig").getOrThrow()
        @Assert(val2.toString(), "None")
    }

    @TestCase
    public func test38(): Unit {
        var conn = MqttConnectOptions()
        var socketFactory = {a: String => TcpSocket("127.0.0.1", 0)}
        conn.setSocketFactory(socketFactory)
        var map = conn.getDebug() //null getTlsClientConfig
        var val1: ToString = map.get("SocketFactory").getOrThrow()
        @Assert(val1.toString(), "SocketFactory")
        var val2: ToString = map.get("TlsClientConfig").getOrThrow()
        @Assert(val2.toString(), "None")
    }

    @TestCase
    public func test39(): Unit {
        var conn = MqttConnectOptions()
        var tlsClientConfig = TlsClientConfig()
        var socketFactory = {a: String => TcpSocket("127.0.0.1", 0)}
        conn.setSocketFactory(socketFactory)
        conn.setTlsClientConfig(tlsClientConfig)
        var map = conn.getDebug()
        var val1: ToString = map.get("SocketFactory").getOrThrow()
        @Assert(val1.toString(), "SocketFactory")
        var val2: ToString = map.get("TlsClientConfig").getOrThrow()
        @Assert(val2.toString(), "TlsClientConfig")
    }

    @TestCase
    public func test40(): Unit {
        var conn = MqttConnectOptions()
        var tlsClientConfig = TlsClientConfig()
        conn.setTlsClientConfig(tlsClientConfig)
        var map = conn.getDebug() //null getSocketFactory
        var val1: ToString = map.get("SocketFactory").getOrThrow()
        @Assert(val1.toString(), "None")
        var val2: ToString = map.get("TlsClientConfig").getOrThrow()
        @Assert(val2.toString(), "TlsClientConfig")
    }
}
class SystemHighResolutionTimer <: HighResolutionTimer {
    public func duration(): Duration {
        return DateTime.now().toUnixTimeStamp()
    }
}