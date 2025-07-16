/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights reserved.
 */
package mqtt4cj.mqttv3

internal import stdx.crypto.crypto.{SecureRandom}
internal import stdx.crypto.digest.*
internal import stdx.encoding.base64.{fromBase64String, toBase64String}
internal import stdx.encoding.hex.{toHexString}
internal import stdx.encoding.url.{URL, UrlSyntaxException}
internal import stdx.net.http.{ClientBuilder, HttpHeaders, WebSocket, WebSocketFrame, WebSocketFrameType}
internal import stdx.net.tls.{CertificateVerifyMode, TlsClientConfig, TlsSocket}
internal import std.collection.{ArrayList, HashMap, HashSet, Map, EquatableCollection, HashMapIterator}
internal import std.collection.{concat, collectArray, collectHashMap, filter, forEach, map, skip}
internal import std.collection.concurrent.{ConcurrentHashMap, ConcurrentLinkedQueue}
internal import std.convert.{Formattable, Parsable}
internal import std.crypto.digest.*
internal import std.fs.{Directory, File, FileInfo, Path, OpenMode, exists, remove, rename}
internal import std.io.{ByteBuffer, InputStream, IOException, IOStream, OutputStream, BufferedOutputStream, copy}
internal import stdx.log.*
internal import stdx.logger.*
internal import std.process.*
internal import std.regex.{Regex}
internal import std.net.{StreamingSocket, TcpSocket, SocketException, SocketTimeoutException, SocketAddress}
internal import std.sync.{AtomicInt64, Condition, IllegalSynchronizationStateException, Mutex, Timer, Semaphore}
internal import std.time.{DateTime}
internal import std.unicode.*

let LOGGER = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "Global")
let EMPTY_BYTE_ARRAY: Array<Byte> = []

extend<T> Option<T> {
    operator func ()(): T {
        this.getOrThrow()
    }
}

func readOneByte(input: InputStream, arr: Array<Byte>): Byte {
    var num: Int64 = 0
    while (num == 0) {
        num = input.read(arr[..1])
        if (num != 1) { // 读取到的字节数
            LOGGER.trace("", "readOneByte", "the stream don't have 1 byte to read, got: ${num}")
        }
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
    var res: Array<Int64> = Array<Int64>(arr.size, repeat: 0)
    for (i in 0..arr.size) {
        res[i] = Int64(arr[i])
    }
    return res
}

extend Thread {
    operator func ==(that: Thread): Bool {
        this.id == that.id && this.name == that.name
    }
    operator func !=(that: Thread): Bool {
        !(this == that)
    }
}

func toString(any: Any, isNone!: Bool = false, objName!: String = "Any", secure!: Bool = false): String {
    if (let Some(v) <- (any as ToString)) {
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

extend<T> ConcurrentLinkedQueue<T> {
    func clear(): Unit {
        while (this.size > 0) {
            this.remove()
        }
    }
}

extend<K, V> ConcurrentHashMap<K, V> {
    func clear(): Unit {
        for ((k, _) in this) {
            this.remove(k)
        }
    }
}

let SHUTDOWN_TIMEOUT = Duration.second * 10
