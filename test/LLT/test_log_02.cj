// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import log.*
from std import unittest.*
from std import unittest.testmacro.*
from std import io.*

main(): Int64 {
    let test = logTest()
    test.logTest10()
    test.logTest11()
    test.logTest12()
    test.logTest13()
    test.logTest14()
    test.logTest15()
    test.logTest16()
    test.logTest17()
    test.logTest18()
    test.logTest19()
    test.logTest20()
    test.logTest21()
    test.logTest22()
    test.logTest23()
    return 0
}

@Test
public class logTest {
    @TestCase
    public func logTest10(): Unit {
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        let out: ByteArrayStream = ByteArrayStream()
        log.setOutput(out)
        log.error("classname", "methodName", "601")
        let res: String = String.fromUtf8(out.readToEnd())
        @Assert(res.contains("classname methodName: key={0} message={1}"), true)
    }

    @TestCase
    public func logTest11(): Unit {
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        let out: ByteArrayStream = ByteArrayStream()
        log.setOutput(out)
        log.error("classname", "methodName", "601", ["415d4", "val22", "valu33333"])
        let res: String = String.fromUtf8(out.readToEnd())
        @Assert(res.contains("classname methodName: key=415d4 message=val22"), true)
    }

    @TestCase
    public func logTest12(): Unit {
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        let out: ByteArrayStream = ByteArrayStream()
        log.setOutput(out)
        log.error("classname", "methodName", "601", ["415d4", "val22", "valu33333"], Exception("ERROR"))
        let res: String = String.fromUtf8(out.readToEnd())
        @Assert(res.contains("classname methodName: key=415d4 message=val22"), true)
        @Assert(res.contains("Exception: ERROR"), true)
    }

    @TestCase
    public func logTest13(): Unit {
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        let out: ByteArrayStream = ByteArrayStream()
        log.setOutput(out)
        log.warn("classname", "methodName", "601")
        let res: String = String.fromUtf8(out.readToEnd())
        @Assert(res.contains("classname methodName: key={0} message={1}"), true)
    }

    @TestCase
    public func logTest14(): Unit {
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        let out: ByteArrayStream = ByteArrayStream()
        log.setOutput(out)
        log.warn("classname", "methodName", "601", ["415d4", "val22", "valu33333"])
        let res: String = String.fromUtf8(out.readToEnd())
        @Assert(res.contains("classname methodName: key=415d4 message=val22"), true)
    }

    @TestCase
    public func logTest15(): Unit {
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        let out: ByteArrayStream = ByteArrayStream()
        log.setOutput(out)
        log.warn("classname", "methodName", "601", ["415d4", "val22", "valu33333"], Exception("ERROR"))
        let res: String = String.fromUtf8(out.readToEnd())
        @Assert(res.contains("classname methodName: key=415d4 message=val22"), true)
        @Assert(res.contains("Exception: ERROR"), true)
    }

    @TestCase
    public func logTest16(): Unit {
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        let out: ByteArrayStream = ByteArrayStream()
        log.setOutput(out)
        // @Assert(log.isLoggable(mqttv3.Logger.DEBUG), false)
        log.level = DEBUG
        @Assert(log.isLoggable(mqttv3.Logger.DEBUG), true)
        log.debug("classname", "methodName", "601")
        let res: String = String.fromUtf8(out.readToEnd())
        @Assert(res.contains("classname methodName: key={0} message={1}"), true)
    }

    @TestCase
    public func logTest17(): Unit {
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        let out: ByteArrayStream = ByteArrayStream()
        log.setOutput(out)
        log.level = DEBUG
        log.debug("classname", "methodName", "601", ["415d4", "val22", "valu33333"])
        let res: String = String.fromUtf8(out.readToEnd())
        @Assert(res.contains("classname methodName: key=415d4 message=val22"), true)
    }

    @TestCase
    public func logTest18(): Unit {
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        let out: ByteArrayStream = ByteArrayStream()
        log.level = DEBUG
        log.setOutput(out)
        log.debug("classname", "methodName", "601", ["415d4", "val22", "valu33333"], Exception("ERROR"))
        let res: String = String.fromUtf8(out.readToEnd())
        @Assert(res.contains("classname methodName: key=415d4 message=val22"), true)
        @Assert(res.contains("Exception: ERROR"), true)
    }

    @TestCase
    public func logTest19(): Unit {
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        let out: ByteArrayStream = ByteArrayStream()
        log.setOutput(out)
        log.level = ALL
        log.trace("classname", "methodName", "601")
        let res: String = String.fromUtf8(out.readToEnd())
        @Assert(res.contains("classname methodName: key={0} message={1}"), true)
    }

    @TestCase
    public func logTest20(): Unit {
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        let out: ByteArrayStream = ByteArrayStream()
        log.setOutput(out)
        log.level = ALL
        log.trace("classname", "methodName", "601", ["415d4", "val22", "valu33333"])
        let res: String = String.fromUtf8(out.readToEnd())
        @Assert(res.contains("classname methodName: key=415d4 message=val22"), true)
    }

    @TestCase
    public func logTest21(): Unit {
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        let out: ByteArrayStream = ByteArrayStream()
        log.setOutput(out)
        log.level = ALL
        log.trace("classname", "methodName", "601", ["415d4", "val22", "valu33333"], Exception("ERROR"))
        let res: String = String.fromUtf8(out.readToEnd())
        @Assert(res.contains("classname methodName: key=415d4 message=val22"), true)
        @Assert(res.contains("Exception: ERROR"), true)
    }

    @TestCase
    public func logTest22(): Unit {
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        let out: ByteArrayStream = ByteArrayStream()
        log.setOutput(out)
        log.level = ALL
        log.setResourceName("resourcename")
        log.trace("classname", "methodName", "601", ["415d4", "val22", "valu33333"], Exception("ERROR"))
        let res: String = String.fromUtf8(out.readToEnd())
        @Assert(res.contains("resourcename"), true)
    }

    @TestCase
    public func logTest23(): Unit {
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        var res = log.formatMessage("601", ["ased", "qwe"])
        @Assert(res, "key={0} message={1}")
    }
}
