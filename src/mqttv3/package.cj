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
from std import collection.concurrent.{ConcurrentHashMap}
from std import convert.{Parsable}
from std import crypto.digest.*
from std import fs.{Directory, File, FileInfo, Path, OpenOption}
from std import format.{Formatter}
from std import io.{ByteArrayStream, InputStream, IOException, IOStream, OutputStream, StringReader, StringWriter, 
    BufferedOutputStream}
from std import log.*
from std import math.{MathExtension, max, min}
from std import objectpool.{ObjectPool}
from std import os.{getEnv}
from std import socket.{StreamingSocket, TcpSocket, SocketException, SocketTimeoutException}
from std import sync.{ReentrantMutex, Monitor, IllegalSynchronizationStateException, AtomicInt64, sleep}
from std import time.{Duration}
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

func sha1(str: String): Array<Byte> {
    if (str.isEmpty()) {
        throw NoneValueException("empty algorithm name")
    }
    let sha1Instance = SHA1()
    return digest(sha1Instance, str)
}

func randomUUID(): Array<Byte> {
    throw Exception("TODO")
}

func toU16Bytes(value: Int64): Array<UInt8> {
    return [UInt8(value >> 8 & 0xff), UInt8(value & 0xff)]
}

@OverflowWrapping
func UInt8ToInt64(arr: Array<UInt8>): Array<Int64> {
    var res: Array<Int64> = Array<Int64>(arr.size, item: 0)
    for (i in 0..arr.size) {
        res[i] = Int64(arr[i])
    }
    return res
}

extend Int64 {
    @OverflowWrapping
    func unsignedRightShift(n: Int64): Int64 {
        if (this < 0) {
            Int64(UInt64(this) >> n)
        } else {
            this >> n
        }
    }
}

let LOGGER = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "Global")

class ByteArray {
    let arr: Array<Byte>
    init(arr: Array<Byte>) {
        this.arr = arr
    }
    static let ByteArrayPool: ObjectPool<ByteArray> = ObjectPool { => ByteArray(Array<Byte>(1024, item: 0))}
    static func acquireByteArray(exceptSize: Int64): ByteArray {
        if (exceptSize > 1024) {
            let arr = Array<Byte>(exceptSize, item: 0)
            let byteArray = ByteArray(arr)
            byteArray
        } else {
            ByteArrayPool.get()
        }
    }
    static func releaseByteArray(byteArray: ByteArray): Unit {
        ByteArrayPool.put(byteArray)
    }
}

let EMPTY_BYTE_ARRAY: Array<Byte> = []

extend Option<T> where T <: Duration {
    operator func *(n: Int64): ?Duration {
        match (this) {
            case Some(v: Duration) => v * n
            case _ => None
        }
    }
}
