//3rd_party_lib:mqtt4cj/build/release/mqtt4cj
from mqtt4cj import mqttv3.*
from std import fs.*
from std import os.posix.*
from std import math.*
from fuzz import fuzz.*
from std import time.*

var returnFlag: Int32 = 0

public func fuzz_MqttDefaultFilePersistence_containsKey(dp: DataProvider): Int32 {
    var mdf = MqttDefaultFilePersistence(dp.consumeString(10))
    try {
        mdf.containsKey(dp.consumeString(10))
    } catch (e: Exception) {
        returnFlag = -1
    }
    return returnFlag
}

main() {
    Fuzzer(fuzz_MqttDefaultFilePersistence_containsKey).startFuzz()
    return 0
}
