// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import fs.*

main(): Int64 {
    let tester = Tester()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class Tester {
    @TestCase
    public func testConstructWithNullPayload(): Unit {
        let head = [1u8, 2u8, 3u8]
        let data: MqttPersistentData = MqttPersistentData("foo", head, 0, head.size, None, 0, 0)
        @Assert(head, data.getHeaderBytes())
        head[0] = 0
        @PowerAssert(head != data.getHeaderBytes())
    }

    @TestCase
    public func t1(): Unit {
        let head = [1u8, 2u8, 3u8]
        let data: MqttPersistentData = MqttPersistentData("foo", head, 0, head.size, [3, 6, 9], 0, 2)
        @Assert(data.getKey(), "foo")
        @Assert(data.getHeaderBytes(), head)
        @Assert(data.getHeaderOffset(), 0)
        @Assert(data.getHeaderLength(), 3)
        @Assert(data.getPayloadBytes(), [3u8,6u8,9u8])
        @Assert(data.getPayloadOffset(), 0)
        @Assert(data.getPayloadLength(), 2)
    }

    let head = [1u8, 2u8, 3u8]
    let payload = [3u8, 6u8, 9u8]
    let data: MqttPersistentData = MqttPersistentData("foo", head, 0, head.size, payload, 0, 2)

    @TestCase
    public func MemoryPersistenceTest(): Unit {
        let mem = MemoryPersistence()
        mem.open("clientid", "serverurl")
        mem.put("data", data)
        let dataval = mem.get("data")
        @PowerAssert(((dataval as MqttPersistentData)?.getKey() ?? "") == "foo")
        @Assert(dataval.getHeaderBytes(), head)
        @Assert(dataval.getHeaderOffset(), 0)
        @Assert(dataval.getHeaderLength(), 3)
        @Assert(dataval.getPayloadBytes(), payload)
        @Assert(dataval.getPayloadOffset(), 0)
        @Assert(dataval.getPayloadLength(), 2)
        for (key in mem.keys()) {
            @Assert(key, "data")
        }
        mem.remove("data1")
        for (key in mem.keys()) {
            println(key)
        }
        println(mem.get("data").getHeaderBytes())
        @PowerAssert(mem.containsKey("data") == true)
        mem.clear()
        @PowerAssert(mem.containsKey("data") == false)
        mem.close()
    }

    @TestCase
    public func MemoryPersistenceTest2(): Unit {
        let mem = MemoryPersistence()
        try {
            mem.get("data")
        } catch (e: MqttPersistenceException) {
            @Assert(e.getMessage(), "MqttException")
            @Assert(e.toString(), "MqttException (0)")
            return
        }
        throw Exception()
    }

    @TestCase
    public func MemoryPersistenceTest3(): Unit {
        let mem = MemoryPersistence()
        @Assert(mem.isClosed())
        mem.open("clientid", "connid")
        @Assert(mem.isClosed() == false)
        mem.close()
        @Assert(mem.isClosed())
    }

    @TestCase
    public func FilePersistenceTest1(): Unit {
        let fil = MqttDefaultFilePersistence()
        try {
            fil.get("data")
        } catch (e: MqttPersistenceException) {
            @Assert(e.getMessage(), "MqttException")
            @Assert(e.toString(), "MqttException (0)")
            return
        }
        throw Exception()
    }

    let logger = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "PersistTest")

    @TestCase
    public func FilePersistenceTest2(): Unit {
        let fil = MqttDefaultFilePersistence()
        fil.open("clientid", "serverurl")
        try {
            fil.put("data", data)
            println(data.getKey())
        } catch (e: MqttPersistenceException) {
            logger.error("class", "func", e.getMessage(), None, e.getCause().getOrThrow())
        }

        let dataval = fil.get("data")
        let mqttPersistentData = (dataval as MqttPersistentData).getOrThrow()
        println(data.getKey())
        println(refEq(data, mqttPersistentData))
        println(mqttPersistentData.getKey())
        println((dataval as MqttPersistentData)?.getKey() ?? "")
        println(data.getHeaderBytes())
        println(mqttPersistentData.getHeaderBytes())
        @PowerAssert(((dataval as MqttPersistentData)?.getKey() ?? "") == "data")
        @Assert(dataval.getHeaderBytes(), [1u8,2u8,3u8,3u8,6u8])
        @Assert(dataval.getHeaderOffset(), 0)
        @Assert(dataval.getHeaderLength(), 5)
        @Assert(dataval.getPayloadBytes(), [])
        @Assert(dataval.getPayloadOffset(), 0)
        @Assert(dataval.getPayloadLength(), 0)
        for (key in fil.keys()) {
            @Assert(key, "data")
        }
        fil.remove("data1")
        for (key in fil.keys()) {
            println(key)
        }
        println(fil.get("data").getHeaderBytes())
        @PowerAssert(fil.containsKey("data") == true)
        println("2.1 ${File.exists("clientid-serverurl/data.msg")}")
        fil.clear()
        println("2.2 ${File.exists("clientid-serverurl/data.msg")}")
        println("2.3 ${Directory.exists("clientid-serverurl")}")
        @PowerAssert(fil.containsKey("data") == false)
        fil.put("k2", data)
        fil.close()
    }

    @TestCase
    public func FilePersistenceTest3(): Unit {
        let fil = MqttDefaultFilePersistence()
        fil.open("c1", "c11")
        fil.open("c1", "c11")
        fil.open("c1", "c12")
        let fil2 = MqttDefaultFilePersistence()
        fil2.open("c1", "c11")
        fil2.open("c2", "c12")
    }

    @TestCase
    public func FilePersistenceTest4(): Unit {
        let fil = MqttDefaultFilePersistence("test4")
        File("test4", Create(false)).close()
        try {
            fil.open("c2", "c11")
        } catch (e: MqttException) {
            return
        }
        throw Exception()
    }

    @TestCase
    public func FilePersistenceTest5(): Unit {
        let fil = MqttDefaultFilePersistence("tes/t5")
        try {
            fil.open("c2", "c11")
        } catch (e: MqttException) {
            return
        }
        throw Exception()
    }

    @TestCase
    public func FilePersistenceTest6(): Unit {
        let fil = MqttDefaultFilePersistence("test6")
        fil.open("c2", "c11")
        @Assert(fil.isClosed() == false)
        fil.close()
        @Assert(fil.isClosed())
    }

    @TestCase
    public func FilePersistenceTest7(): Unit {
        Directory.create("1-1")
        let file = File.create("1-1/key.msg.bup")
        file.write(b"asd")
        let fil = MqttDefaultFilePersistence()
        fil.open("1", "1")
        @Assert(fil.get("key").getHeaderBytes(), b"asd")
    }

    @TestCase
    public func FilePersistenceTest8(): Unit {
        let fil = MqttDefaultFilePersistence()
        fil.open("8", "8")
        fil.put("1", data)
        fil.put("1", data)
    }

    @TestCase
    public func FilePersistenceTest9(): Unit {
        let fil = MqttDefaultFilePersistence()
        fil.open("c1", "c11")
        let fil2 = MqttDefaultFilePersistence()
        try {
            fil2.open("c1", "c11")
        } catch (e: MqttException) {
            return
        }
        throw Exception()
    }
}
