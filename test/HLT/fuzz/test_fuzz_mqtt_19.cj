//3rd_party_lib:mqtt4cj/build/release/mqtt4cj
from mqtt4cj import mqttv3.*
from std import fs.*
from std import os.posix.*
from std import math.*
from fuzz import fuzz.*
from std import time.*

var returnFlag: Int32 = 0

public func fuzz_MqttReceivedMessage_setMessageId(dp: DataProvider): Int32 {
    var message = MqttReceivedMessage()
    try {
        message.setMessageId(dp.consumeInt64())
    } catch (e: Exception) {
        returnFlag = -1
    }
    return returnFlag
}

main() {
    Fuzzer(fuzz_MqttReceivedMessage_setMessageId).startFuzz()
    return 0
}
