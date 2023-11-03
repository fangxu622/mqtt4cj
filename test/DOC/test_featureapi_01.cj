// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from mqtt4cj import mqttv3.*
from std import log.*
from std import unittest.*
from std import unittest.testmacro.*
from std import io.*

main() {
    let ccc = Test_FeatureApi01()
    ccc.execute()
    ccc.printResult()
    0
}
@Test
public class Test_FeatureApi01 {
    @TestCase
    public func testFeatureApi01(): Unit {
        let log = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "logTest")
        let out: ByteArrayStream = ByteArrayStream()
        log.setOutput(out)
        log.info("classname", "methodName", "118", None, Exception("ERROR"))
        let res: String = String.fromUtf8(out.readToEnd())
        @Assert(res.contains("classname methodName: <200=internalSend key={0} message={1} token={2}"), true)
        @Assert(res.contains("Exception: ERROR"), true)
    }
}