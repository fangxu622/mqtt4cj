// EXEC: cjc %import-path %L %l %f 
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*
from std import time.*

main(): Int64 {
    let tester = Tester()
    tester.execute()
    tester.printResult()
    tester.getTestInfo().errorCount + tester.getTestInfo().failedCount
}

@Test
public class Tester {
    @TestCase
    public func testValidateURI(): Unit {
        NetworkModuleService.validateURI("tcp://host_literal:1883")
        NetworkModuleService.validateURI("ssl://host_literal:8883")
        NetworkModuleService.validateURI("ws://host_literal:80/path/to/ws")
        NetworkModuleService.validateURI("wss://host_literal:443/path/to/ws")
    }

    public func failEmptyUri(): Unit {
        try {
            NetworkModuleService.validateURI("")
            throw Exception("Must fail: Empty URI")
        } catch (e: IllegalArgumentException) {
            @Assert("missing scheme in broker URI: ", e.message)
        }
    }

    @TestCase
    public func failInvalidUri(): Unit {
        try {
            NetworkModuleService.validateURI("no URI at all")
            throw Exception("Must fail: Can't parse string to URI")
        } catch (e: IllegalArgumentException) {
            @Assert("Can't parse string to URI \"no URI at all\"", e.message)
        }
    }

    @TestCase
    public func failWithPathOnTcpUri(): Unit {
        try {
            NetworkModuleService.validateURI("tcp://host_literal:1883/somePath")
            throw Exception("Must fail: URI path must be empty")
        } catch (e: IllegalArgumentException) {
            @Assert("URI path must be empty \"tcp://host_literal:1883/somePath\"", e.message)
        }
    }

    @TestCase
    public func failWithPathOnSslUri(): Unit {
        try{
            NetworkModuleService.validateURI("ssl://host_literal:1883/somePath")
        }catch (e:IllegalArgumentException) {
            return
        }
        throw Exception("expected = IllegalArgumentException")
    }

    @TestCase
    public func failWithUnsuppurtedSchemeUri(): Unit {
        try {
            NetworkModuleService.validateURI("unknown://host_literal:1883")
            throw Exception("Must fail: Unknow scheme")
        } catch (e: IllegalArgumentException) {
            @Assert("no NetworkModule installed for scheme \"unknown\" of URI \"unknown://host_literal:1883\"", e.message)
        }
    }

    @TestCase
    public func testCreateInstance(): Unit {
        let brokerUri = "tcp://localhost:666"
        let options = MqttConnectOptions()
        options.setConnectionTimeout(Duration.second * 234)
        let clientId = ""

        let result: NetworkModule = NetworkModuleService.createInstance(brokerUri, options, clientId)

        @Assert(result is TCPNetworkModule)
        @Assert(brokerUri, result.getServerURI())
    }
}
