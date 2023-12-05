/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

from crypto import crypto.{SecureRandom}
from crypto import digest.*
from encoding import base64.{fromBase64String, toBase64String}
from encoding import hex.{toHexString}
from encoding import url.{URL, UrlSyntaxException}
from net import http.{ClientBuilder, HttpHeaders, WebSocket, WebSocketFrame, WebSocketFrameType}
from net import tls.{CertificateVerifyMode, TlsClientConfig, TlsSocket}
from std import collection.{ArrayList, HashMap, HashSet, Map, EquatableCollection, HashMapIterator}
from std import collection.{concat, collectArray, collectHashMap, filter, forEach, map, skip}
from std import collection.concurrent.{ConcurrentHashMap, NonBlockingQueue}
from std import convert.{Parsable}
from std import crypto.digest.*
from std import fs.{Directory, File, FileInfo, Path, OpenOption}
from std import format.{Formatter}
from std import io.{ByteArrayStream, InputStream, IOException, IOStream, OutputStream, BufferedOutputStream}
from std import log.*
from std import math.{MathExtension, max, min}
from std import objectpool.{ObjectPool}
from std import os.{getEnv}
from std import os.process.*
from std import regex.{Regex}
from std import socket.{StreamingSocket, TcpSocket, SocketException, SocketTimeoutException}
from std import sync.{AtomicInt64, IllegalSynchronizationStateException, Monitor, ReentrantMutex, Timer, Semaphore, 
    sleep}
from std import time.{Duration, DateTime}
from std import unicode.{UnicodeExtension}

extend Option<T> {
    operator func ()(): T {
        this.getOrThrow()
    }
}

func readOneByte(input: InputStream, arr: Array<Byte>): Byte {
    let num: Int64 = input.read(arr[..1])
    if (num != 1) { // 读取到的字节数
        throw IllegalStateException("the stream don't have 1 byte to read")
    }
    arr[0]
}
func readUInt16(input: InputStream): Int64 {
    let shortArray: Array<UInt8> = [0u8, 0u8]
    let num: Int64 = input.read(shortArray[..2])
    if (num != 2) { // 读取到的字节数
        throw IllegalStateException("the stream don't have 2 bytes to read")
    }
    return Int64.parse("0x" + toHexString(shortArray))
}

func toU16Bytes(value: Int64): Array<UInt8> {
    return [UInt8(value >> 8 & 0xff), UInt8(value & 0xff)]
}

@OverflowWrapping
func byte2Int64(arr: Array<UInt8>): Array<Int64> {
    var res: Array<Int64> = Array<Int64>(arr.size, item: 0)
    for (i in 0..arr.size) {
        res[i] = Int64(arr[i])
    }
    return res
}

let LOGGER = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "Global")

let EMPTY_BYTE_ARRAY: Array<Byte> = []

extend Option<T> where T <: Duration {
    operator func *(n: Int64): ?Duration {
        match (this) {
            case Some(v: Duration) => v * n
            case _ => None
        }
    }
}

extend Thread {
    operator func ==(that: Thread): Bool {
        this.id == that.id
        this.name == that.name
    }
    operator func !=(that: Thread): Bool {
        !(this == that)
    }
}

func toString(any: Any, isNone!: Bool = false, objName!: String = "Any", secure!: Bool = false): String {
    if (let Some(v) <- any as ToString) {
        return if (secure) {
            objName
        } else {
            v.toString()
        }
    }
    return if (isNone) {
        return "None"
    } else {
        return objName
    }
}

extend NonBlockingQueue<T> {
    func clear(): Unit {
        while (this.size > 0) {
            this.dequeue()
        }
    }
}

extend ConcurrentHashMap<K, V> {
    func clear(): Unit {
        for ((k, _) in this) {
            this.remove(k)
        }
    }
}

let SHUTDOWN_TIMEOUT = Duration.second * 10
