// DEPENDENCE: server.cj
// DEPENDENCE: tcp_test.cj
// DEPENDENCE: tls_test.cj
// DEPENDENCE: ws_test.cj
// DEPENDENCE: wss_test.cj
// DEPENDENCE: selfsign.crt
// DEPENDENCE: selfsign1.crt
// DEPENDENCE: private.pem
// DEPENDENCE: private1.pem
// EXEC: cjc %import-path %L %l %f server.cj tcp_test.cj tls_test.cj ws_test.cj wss_test.cj
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import unittest.*
from std import unittest.testmacro.*

main(): Int64 {
    var code = 0

    setupTcpServer()
    setupTlsServer()
    setupWsServer()
    setupWssServer()
    println("tcp:${tcpport} tls:${tlsport} ws:${wsport} wss:${wssport}")

    let tester1 = TcpTester()
    tester1.execute()
    tester1.printResult()
    let info1 = tester1.getTestInfo()

    let tester2 = TlsTester()
    tester2.execute()
    tester2.printResult()
    let info2 = tester2.getTestInfo()

    let tester3 = WsTester()
    tester3.execute()
    tester3.printResult()
    let info3 = tester3.getTestInfo()

    let tester4 = WssTester()
    tester4.execute()
    tester4.printResult()
    let info4 = tester4.getTestInfo()

    info1.errorCount + info1.failedCount + info2.errorCount + info2.failedCount + info3.errorCount + info3.failedCount +
        info4.errorCount + info4.failedCount
    return 0
}
