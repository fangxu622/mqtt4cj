//3rd_party_lib:mqtt4cj/build/release/mqtt4cj
from mqtt4cj import mqttv3.*
from std import fs.*
from std import os.posix.*
from std import math.*
from fuzz import fuzz.*
from std import time.*

var returnFlag: Int32 = 0

public func fuzz_MqttTopic_publish(dp: DataProvider): Int32 {
    var mp = MemoryPersistence()
    mp.open("", "")
    var comm = ClientComms.build(
        MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", ""),
        mp,
        TimerPingSender(),
        SystemHighResolutionTimer()
    )
    var mt = MqttTopic(dp.consumeString(10), comm)
    try {
        mt.publish(dp.consumeUInt8s(10), 0, false)
    } catch (e: Exception) {
        returnFlag = -1
    }
    return returnFlag
}

main() {
    Fuzzer(fuzz_MqttTopic_publish).startFuzz()
    return 0
}

class SystemHighResolutionTimer <: HighResolutionTimer {
    public func duration(): Duration {
        return DateTime.now().toUnixTimeStamp()
    }
}
