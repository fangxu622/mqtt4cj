package mqttv3

from encoding import base64.{fromBase64String, toBase64String}
from encoding import url.{URL, UrlSyntaxException}
from encoding import hex.{toHexString}
from crypto import crypto.SecureRandom
from net import tls.TlsSocket
from net import http.{WebSocket, WebSocketFrameType}
from std import collection.{ArrayList, collectArray, filter, forEach, map, skip, HashMap, HashSet}
from std import fs.{Directory, File, FileInfo, Path, OpenOption}
from std import io.{InputStream, IOException, IOStream, OutputStream, StringReader, StringWriter}
from std import os.getEnv
from std import sync.ReentrantMutex
from std import socket.{StreamingSocket, TcpSocket, SocketException, SocketTimeoutException}
from std import time.{Duration}
from std import unicode.UnicodeExtension
from std import fs.{Directory, File, FileInfo, Path, OpenOption}
from std import io.{InputStream, ByteArrayStream}
from std import convert.{Parsable}
from std import math.{MathExtension}
from std import log.*

extend Option<T> {
    operator func ()(): T {
        this.getOrThrow()
    }
}

func readOneByte(input: InputStream, arr: Array<Byte>): Byte {
    input.read(arr[..1])
    arr[0]
}

func readFirstByte(input: InputStream, arr: Array<Byte>): Byte {
    let num: Int64 = input.read(arr[..1])
    if (num == 0) {
        throw IllegalStateException("the stream is null")
    }
    arr[0]
}

func sha1(str: String): Array<Byte> {
    str
    throw Exception("TODO")
}

func randomUUID(): Array<Byte> {
    throw Exception("TODO")
}

func writeShort(value: Int64): Array<UInt8> {
    let byte1 = UInt8(value.unsignedRightShift(8)) & 0xFF
    let byte2 = UInt8(value.unsignedRightShift(0)) & 0xFF
    return [byte1, byte2]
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
