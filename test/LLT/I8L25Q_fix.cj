// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import log.*
from std import unittest.*
from std import unittest.testmacro.*
from std import io.*
from std import time.*

main(): Int64 {
    let test = I8L25Q_fix()
    test.Test1()
    test.Test2()
    return 0
}

@Test
public class I8L25Q_fix {
    @TestCase
    public func Test1(): Unit {
        var flag = 1
        try {
            MqttConnect("love", -1, true, Duration.second * 30309, "zyf", ['a', 'b', 'c', '1', '2', '3'], MqttMessage(), "love")
        } catch (e: IllegalArgumentException) {
            flag = 0
        }
        @Assert(flag, 0)
    }

    @TestCase
    public func Test2(): Unit {
        var flag = 0
        try {
            MqttConnect("love", MqttConnectOptions.MQTT_VERSION_3_1, true, Duration.second * 30309, "zyf", ['a', 'b', 'c', '1', '2', '3'],
                MqttMessage(), "love")
        } catch (e: IllegalArgumentException) {
            flag = 1
        }
        @Assert(flag, 0)
    }
}
