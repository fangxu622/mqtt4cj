//3rd_party_lib:mqtt4cj/build/release/mqtt4cj
from mqtt4cj import mqttv3.*
from std import fs.*
from std import os.posix.*
from std import math.*
from fuzz import fuzz.*
from std import time.*

var returnFlag: Int32 = 0

public func fuzz_MqttConnectOptions_setPassword(dp: DataProvider): Int32 {
    var conn = MqttConnectOptions()
    try {
        var arr: Array<Rune> = [Char(dp.consumeUInt16())]
        conn.setPassword(arr)
    } catch (e: Exception) {
        returnFlag = -1
    }
    return returnFlag
}

main() {
    Fuzzer(fuzz_MqttConnectOptions_setPassword).startFuzz()
    return 0
}
