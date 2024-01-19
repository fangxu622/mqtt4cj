@Test
class WsTester {
    @TestCase
    func t1() {
        let fatory = WebSocketNetworkModuleFactory()
        let netModule = fatory.createNetworkModule(URL.parse("ws://127.0.0.1:${wsport}/ws"), MqttConnectOptions(),
            "clientId1")
        netModule.start()
        let input = netModule.getOutputStream()
        input.write(b"this is a ws msg")
        input.flush()
        let output = netModule.getInputStream()
        let buf = Array<Byte>(1024, item: 0)
        sleep(Duration.second * 1)
        let size = output.read(buf)
        println(String.fromUtf8(buf[..size]))
        
        input.write(b"this is a ws msg2")
        input.flush()
        sleep(Duration.second * 1)
        let len = output.read(buf)
        println(String.fromUtf8(buf[..len]))

        println(netModule.getServerURI())
        netModule.stop()
    }
    @TestCase
    func t2() {
        let factory = WebSocketNetworkModuleFactory()
        let map = factory.getSupportedUriSchemes()
        @PowerAssert(map.size == 1)
        @PowerAssert(map.contains("ws"))
    }
    @TestCase
    func t3() {
        let factory = WebSocketNetworkModuleFactory()
            factory.validateURI(illegalurl)
        // try {
        // } catch (e: IllegalArgumentException) {
        //     // @PowerAssert(e.message == "URI path must be empty \"${illegalurl}\"")
        //     return
        // }
        // throw Exception()
    }
    @TestCase
    func t4() {
        let factory = WebSocketNetworkModuleFactory()
        factory.createNetworkModule(url, MqttConnectOptions(), "clientId")
            factory.createNetworkModule(illegalurl, MqttConnectOptions(), "clientId")
        // try {
        // } catch (e: IllegalArgumentException) {
        //     return
        // }
        // throw Exception()
    }
    @TestCase
    func t5() {
        let netModule = WebSocketNetworkModule(url,"",factory:None,connTimeout:None,customWebsocketHeaders:HashMap<String, String>([("k1","v1")]))
        try {
            netModule.start()
        }catch (e:Exception) {
            println(e.message)
        }
    }
}
