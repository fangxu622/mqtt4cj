//3rd_party_lib:mqtt4cj/build/release/mqtt4cj
from mqtt4cj import mqttv3.*
from std import fs.*
from std import os.posix.*
from std import math.*
from fuzz import fuzz.*
from std import time.*

var returnFlag: Int32 = 0

public func fuzz_Logger_log(dp: DataProvider): Int32 {
    let log: Logger = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "CLASS_NAME")
    var mqttlog: MqttLogger= (log as MqttLogger).getOrThrow()
    try {
        mqttlog.log(1,dp.consumeString(10),dp.consumeString(10),dp.consumeString(10),None,None)
    } catch (e: Exception) {
        returnFlag = -1
    }
    return returnFlag
}

main() {
    Fuzzer(fuzz_Logger_log).startFuzz()
    return 0
}
