// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import fs.*
from std import io.*
from std import socket.*
from net import tls.*
from std import collection.HashMap
from std import time.{Duration, DateTime}

main(): Int64 {
    let tester = TestTools()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class TestTools {
    @TestCase
    public func test01(): Unit {
        var flag = 0
        var mb = MultiByteInteger(1,2)
        flag = mb.getEncodedLength()
        @Assert(flag, 2)
    }
}
