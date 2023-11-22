@Test
class TlsTester {
    @TestCase
    func t1() {
        let certPem = String.fromUtf8(File("./selfsign.crt", OpenOption.Open(true, false)).readToEnd())
        let certificate = X509Certificate.decodeFromPem(certPem)
        let keyPem = String.fromUtf8(File("./private.pem", OpenOption.Open(true, false)).readToEnd())
        let privateKey = PrivateKey.decodeFromPem(keyPem, password: "12345678")
        var cfg = TlsClientConfig()
        cfg.verifyMode = CustomCA(certificate)

        let fatory = TLSNetworkModuleFactory()
        let opt = MqttConnectOptions()
        opt.setTlsClientConfig(cfg)
        let netModule = fatory.createNetworkModule(URL.parse("tls://127.0.0.1:${tlsport}"), opt, "clientId1")
        netModule.start()
        let input = netModule.getOutputStream()
        input.write(b"this is a tls msg")
        input.flush()
        let output = netModule.getInputStream()
        let buf = Array<Byte>(1024, item: 0)
        let size = output.read(buf)
        println(String.fromUtf8(buf[..size]))
        println(netModule.getServerURI())
        netModule.stop()
    }
    @TestCase
    func t2() {
        let factory = TLSNetworkModuleFactory()
        let map = factory.getSupportedUriSchemes()
        @PowerAssert(map.size == 1)
        @PowerAssert(map.contains("ssl"))
    }
    @TestCase
    func t3() {
        let factory = TLSNetworkModuleFactory()
        try {
            factory.validateURI(illegalurl)
        } catch (e: IllegalArgumentException) {
            // @PowerAssert(e.message == "URI path must be empty \"${illegalurl}\"")
            return
        }
        throw Exception()
    }
    @TestCase
    func t4() {
        let factory = TLSNetworkModuleFactory()
        factory.createNetworkModule(url, MqttConnectOptions(), "clientId")
        try {
            factory.createNetworkModule(illegalurl, MqttConnectOptions(), "clientId")
        } catch (e: IllegalArgumentException) {
            return
        }
        throw Exception()
    }
    @TestCase
    func t5() {
        let netModule = TLSNetworkModule(url,"",factory: {str:String=>TcpSocket("127.0.0.1",tlsport)},cfg:tlsClientConfig)
        try {
            netModule.start()
        }catch (e:MqttException) {
            println(e.message)
        }
    }
}
