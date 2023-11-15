# mqtt4cj 库

### 介绍

MQTT（Message Queuing Telemetry Transport，消息队列遥测传输协议），用极少的代码和有限的带宽，为连接远程设备提供实时可靠的消息服务

### 1 工具类

前置条件：NA 

场景：
1. 提供日志等使用工具。
提供7个级别的输出方法，可输出 className、methodName、message、exception 等信息
    OFF
    ERROR
    WARN
    INFO
    DEBUG
    TRACE
    ALL

约束：NA

可靠性：NA

#### 1.1 客户端全流程的日志工具

提供一个客户端全流程的日志工具

##### 1.1.1 主要接口

```cangjie
public interface Logger {
    /* mqtt4cj 日志级别 */
    static prop OFF: Int64
    static prop ERROR: Int64
    static prop WARN: Int64
    static prop INFO: Int64
    static prop DEBUG: Int64
    static prop TRACE: Int64
    static prop ALL: Int64

    /* 日志级别属性 */
    mut prop level: LogLevel

    /*
     * 设置日志输出流
     * 参数 output - 输出流
     */
    func setOutput(output: OutputStream): Unit

    /*
     * 对象初始化
     * 参数 messageCatalog - logger 资源
     * 参数 loggerID - 设置生成的 Logger 对象的 ID 名
     * 参数 resourceName - 设置生成的 Logger 对象的资源名
     */
    func initialise(messageCatalog: HashMap<String, String>, loggerID: String, resourceName: String): Unit

    /*
     * 设置资源名
     * 参数 logContext - logger 资源名
     */
    func setResourceName(logContext: String): Unit

    /*
     * 判断该日志级别是否可打印
     * 参数 level - mqtt4cj 日志级别
     * 返回值 Bool - 是否可打印
     */
    func isLoggable(level: Int64): Bool

    /*
     * 打印 off 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     */
    func off(sourceClass: String, sourceMethod: String, msg: String): Unit

    /*
     * 打印 off 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     */
    func off(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    /*
     * 打印 off 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     * 参数 thrown - 异常
     */
    func off(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    /*
     * 打印 error 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     */
    func error(sourceClass: String, sourceMethod: String, msg: String): Unit

    /*
     * 打印 error 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     */
    func error(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    /*
     * 打印 error 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     * 参数 thrown - 异常
     */
    func error(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit


    /*
     * 打印 warn 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     */
    func warn(sourceClass: String, sourceMethod: String, msg: String): Unit

    /*
     * 打印 warn 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     */
    func warn(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    /*
     * 打印 warn 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     * 参数 thrown - 异常
     */
    func warn(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    /*
     * 打印 info 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     */
    func info(sourceClass: String, sourceMethod: String, msg: String): Unit


    /*
     * 打印 info 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     */
    func info(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    /*
     * 打印 info 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     * 参数 thrown - 异常
     */
    func info(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    /*
     * 打印 debug 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     */
    func debug(sourceClass: String, sourceMethod: String, msg: String): Unit

    /*
     * 打印 debug 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     */
    func debug(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    /*
     * 打印 debug 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     * 参数 thrown - 异常
     */
    func debug(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    /*
     * 打印 trace 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     */
    func trace(sourceClass: String, sourceMethod: String, msg: String): Unit

    /*
     * 打印 trace 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     */
    func trace(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    /*
     * 打印 trace 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     * 参数 thrown - 异常
     */
    func trace(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    /*
     * 打印 all 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     */
    func all(sourceClass: String, sourceMethod: String, msg: String): Unit

    /*
     * 打印 all 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     */
    func all(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    /*
     * 打印 all 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     * 参数 thrown - 异常
     */
    func all(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit
    
    /*
     * 根据传入的 msg，从 logger 资源里获取对应的信息
     * 参数 msg - 传入要查询的 String
     * 参数 inserts - 额外参数
     * 返回值 String - 返回获取到了信息
     */
    func formatMessage(msg: String, inserts: ?Array<ToString>): String
}

public class LoggerFactory {
    /*
     * 生成 Logger 对象
     * 参数 messageCatalogName - logger 资源
     * 参数 loggerID - 设置生成的 Logger 对象的 ID 名
     * 返回值 Logger - 返回 Logger 对象
     */
    public static func getLogger(messageCatalogName: HashMap<String, String>, loggerID: String): Logger
}

public class MqttLogger <: Logger {
    /*
     * 设置日志输出流
     * 参数 output - 输出流
     */
    public func setOutput(output: OutputStream): Unit

    /*
     * 对象初始化
     * 参数 messageCatalog - logger 资源
     * 参数 loggerID - 设置生成的 Logger 对象的 ID 名
     * 参数 resourceName - 设置生成的 Logger 对象的资源名
     */
    public func initialise(messageCatalog: HashMap<String, String>, loggerID: String, resourceName: String): Unit

    /*
     * 设置资源名
     * 参数 logContext - logger 资源名
     */
    public func setResourceName(logContext: String): Unit

    /*
     * 判断该日志级别是否可打印
     * 参数 level - mqtt4cj 日志级别
     * 返回值 Bool - 是否可打印
     */
    public func isLoggable(level: Int64): Bool

    /*
     * 打印 off 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     */
    public func off(sourceClass: String, sourceMethod: String, msg: String): Unit

    /*
     * 打印 off 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     */
    public func off(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    /*
     * 打印 off 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     * 参数 thrown - 异常
     */
    public func off(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    /*
     * 打印 error 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     */
    public func error(sourceClass: String, sourceMethod: String, msg: String): Unit

    /*
     * 打印 error 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     */
    public func error(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    /*
     * 打印 error 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     * 参数 thrown - 异常
     */
    public func error(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit


    /*
     * 打印 warn 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     */
    public func warn(sourceClass: String, sourceMethod: String, msg: String): Unit

    /*
     * 打印 warn 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     */
    public func warn(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    /*
     * 打印 warn 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     * 参数 thrown - 异常
     */
    public func warn(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    /*
     * 打印 info 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     */
    public func info(sourceClass: String, sourceMethod: String, msg: String): Unit


    /*
     * 打印 info 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     */
    public func info(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    /*
     * 打印 info 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     * 参数 thrown - 异常
     */
    public func info(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    /*
     * 打印 debug 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     */
    public func debug(sourceClass: String, sourceMethod: String, msg: String): Unit

    /*
     * 打印 debug 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     */
    public func debug(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    /*
     * 打印 debug 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     * 参数 thrown - 异常
     */
    public func debug(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    /*
     * 打印 trace 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     */
    public func trace(sourceClass: String, sourceMethod: String, msg: String): Unit

    /*
     * 打印 trace 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     */
    public func trace(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    /*
     * 打印 trace 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     * 参数 thrown - 异常
     */
    public func trace(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    /*
     * 打印 all 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     */
    public func all(sourceClass: String, sourceMethod: String, msg: String): Unit

    /*
     * 打印 all 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     */
    public func all(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    /*
     * 打印 all 级别日志
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     * 参数 thrown - 异常
     */
    public func all(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    /*
     * 打印指定级别的日志
     * 参数 level - mqtt4cj 日志级别
     * 参数 sourceClass - 类名
     * 参数 sourceMethod - 方法名
     * 参数 msg - 日志消息的键
     * 参数 inserts - 消息值数组
     * 参数 thrown - 异常
     */
    public func log(level: Int64,sourceClass: String,sourceMethod: String,msg: String,inserts: ?Array<ToString>,thrown: ?Exception): Unit

    /*
     * 根据传入的 msg，从 logger 资源里获取对应的信息
     * 参数 msg - 传入要查询的 String
     * 参数 inserts - 额外参数
     * 返回值 String - 返回获取到了信息
     */
    public func formatMessage(msg: String, inserts: ?Array<ToString>): String
}
```

##### 1.1.2 示例

```cangjie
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
```

执行结果如下：

```shell
[ PASSED ] CASE: testFeatureApi01
```

#### 1.2 InputStream
##### 1.2.1 主要接口
```cangjie
public class CountingInputStream <: InputStream {
    /*
     * 对象初始化
     * 参数 counterStream - 输入流
     */
    public init(counterStream: InputStream)
    /*
     * 读取流数据
     * 返回值 Int64 - 读取到的一个字节
     */
    public func read(): Int64
    /*
     * 计数读取到了多少字节
     * 返回值 Int64 - 读取到的字节个数
     */
    public func getCounter(): Int64
    /*
     * 初始化计数
     */
    public func resetCounter(): Unit 
}
```

### 2 持久化
前置条件：NA 

场景：
1. 提供数据持久化功能

约束：NA

可靠性：NA

#### 2.1 persistable 可持久化的数据对象
##### 2.1.1 主要接口
```cangjie
public interface MqttPersistable {
    /**
     * 返回数组中的头字节。字节以getHeaderOffset()开始，长度为getHeaderLength()。
     * @return 头字节
     * @throws MqttPersistenceException 如果失败
     */
    func getHeaderBytes(): Array<UInt8>

    /**
     * 返回header长度
     * @return header长度
     * @throws MqttPersistenceException 如果失败
     */
    func getHeaderLength(): Int64

    /**
     * 返回 getHeaderBytes()返回的字节数组中header起始偏移量
     * @return header的偏移量
     * @throws MqttPersistenceException 如果失败
     *
     */
    func getHeaderOffset(): Int64

    /**
     * 返回数组中的有效负载字节。字节以getPayloadOffset()开始，长度为getPayloadLlength()。
     * @return the payload bytes.
     * @throws MqttPersistenceException 如果失败
     */
    func getPayloadBytes(): Array<UInt8>

    /**
     * 返回payload长度
     * @return payload长度
     * @throws MqttPersistenceException 如果失败
     */
    func getPayloadLength(): Int64

    /**
     * 返回 getPayloadBytes()返回的字节数组中payload起始偏移量
     * @return payload起始offset.
     * @throws MqttPersistenceException 如果失败
     */
    func getPayloadOffset(): Int64
}
public class MqttPersistentData <: MqttPersistable {
    /**
     * 构造函数
     * @param key     key
     * @param header  header
     * @param hOffset header中header字节的起始偏移量
     * @param hLength header中header字节长度
     * @param payload payload 若None则空数组
     * @param pOffset payload中payload字节的起始偏移量 若None则0
     * @param pLength payload中payload字节长度 若None则0
     */
    public init(
        key: String,
        header: Array<Byte>,
        hOffset: Int,
        hLength: Int,
        payload: ?Array<Byte>,
        pOffset: ?Int,
        pLength: ?Int
    )
    public func getKey(): String
    public func getHeaderBytes(): Array<Byte>
    public func getHeaderLength()
    public func getHeaderOffset()
    public func getPayloadBytes(): Array<Byte>
    public func getPayloadLength()
    public func getPayloadOffset()
}
```

#### 2.2 persistence 持久化策略（内存/文件）
##### 2.2.1 主要接口
```cangjie
/**
   持久化策略
 */
public interface MqttClientPersistence <: Resource {
    /**
     * 初始化持久存储
     * @param clientId clientId
     * @param serverURI serverURI
     * @throws MqttPersistenceException 若open失败
     */
    func open(clientId: String, serverURI: String): Unit

    /**
     * 关闭
     * @throws MqttPersistenceException 若close失败
     */
    func close(): Unit

    /**
     * 将指定的数据放入持久存储区
     * @param key 数据的键，稍后将使用它来检索它
     * @param persistable 要保存的数据
     * @throws MqttPersistenceException 若保存失败
     */
    func put(key: String, persistable: MqttPersistable): Unit

    /**
     * 获取数据
     * @param key 数据的键，这是在最初保存数据时使用的
     * @return 数据
     * @throws MqttPersistenceException 若获取失败
     */
    func get(key: String): MqttPersistable

    /**
     * 删除数据
     * @param key 数据的键
     * @throws MqttPersistenceException 若删除失败
     */
    func remove(key: String): Unit

    /**
     * 返回数据键迭代器
     * @return 数据键迭代器
     * @throws MqttPersistenceException 若获取失败
     */
    func keys(): Iterator<String>

    /**
     * 清除所有数据
     * @throws MqttPersistenceException 若清除失败
     */
    func clear(): Unit

    /**
     * 检查是否存在数据键
     * @param key 数据键
     * @return True 若key存在
     * @throws MqttPersistenceException 若检查失败
     */
    func containsKey(key: String): Bool
}

/**
 * 使用内存持久化
 * 在不需要跨客户端或设备重新启动内存的情况下，可以使用这种内存持久性。在需要可靠性的情况下，比如将 clean 会话设置为 false，那么应该使用非易失性形式的持久性
 * API参考MqttClientPersistence
 */
public class MemoryPersistence <: MqttClientPersistence {
    public func close(): Unit
    public func isClosed(): Bool
    public func keys(): Iterator<String>
    public func get(key: String): MqttPersistable
    public func open(_: String, _: String): Unit
    public func put(key: String, persistable: MqttPersistable): Unit
    public func remove(key: String): Unit
    public func clear(): Unit
    public func containsKey(key: String): Bool
}

/**
 * 使用文件持久化
 * 创建持久性对象时指定一个目录。
 * 然后打开持久性(参见 open (String，String))时，将在此客户端 ID 和连接键的基底下创建一个子目录。这允许多个客户端共享一个持久性基目录。
 * API参考MqttClientPersistence
 */
public class MqttDefaultFilePersistence <: MqttClientPersistence {
    public init()
    /*
     * 在指定的目录中创建基于文件的持久性数据存储区。
     * @param directory 持久化目录
     */
    public init(directory: String)
    public func open(clientId: String, theConnection: String): Unit
    public func close(): Unit
    public func isClosed(): Bool
    /**
     * 将指定的持久性数据写入之前指定的持久性目录。此方法使用安全的覆盖策略来确保 IO 错误不会丢失消息。
     * @param message 数据
     * @throws MqttPersistenceException 若持久化失败
     */
    public func put(key: String, message: MqttPersistable): Unit
    public func get(key: String): MqttPersistable
    /**
     * 从先前指定的持久性目录中删除具有指定键的数据
     * @param key 数据键
     * @throws MqttPersistenceException 若操作失败
     */
    public func remove(key: String): Unit
    /**
     * 返回以前指定的持久性目录中的所有持久性数据
     * @return 所有数据键
     * @throws MqttPersistenceException 若操作失败
     */
    public func keys(): Iterator<String>
    public func containsKey(key: String): Bool
    public func clear(): Unit
}

```

### 3 实体类 描述用于传输的报文信息
前置条件：NA 

场景：
1. 提供消息，报文等实体类
![继承关系](./assets/mqttwire.png "继承关系")
消息 -> 报文 -> 字节 -> socket

约束：NA

可靠性：NA
#### 3.1 MqttWireMessage
##### 3.1.1 主要接口
```cangjie
public abstract class MqttWireMessage {
    /*
     * 消息基类 对象初始化
     * 参数 typeT - 消息类别
     */
    public init(typeT: UInt8)

    /*
     * 获取负载body
     * 返回值 Array<UInt8> - 负载body
     */
    public open func getPayload(): Array<UInt8>

    /*
     * 获取消息类别
     * 返回值 UInt8 - 消息类别
     */
    public func getType(): UInt8

    /*
     * 获取mqtt message ID
     * 返回值 Int64 - message ID
     */
    public func getMessageId(): Int64 

    /*
     * 设置 mqtt message ID
     * 参数 msgId - message ID
     */
    public func setMessageId(msgId: Int64): Unit

    /*
     * 获取message key
     * 返回值 String - key
     */
    public open func getKey(): String

    /*
     * 获取消息头 信息
     * 返回值 Array<UInt8>  - 头信息
     */
    public func getHeader(): Array<UInt8>

    /*
     * 设置信息id是否必须
     * 返回值 Bool - 是否必须
     */
    public open func isMessageIdRequired(): Bool

    /*
     * 创建MqttWireMessage具体子类的静态方法
     * 参数 data - MqttPersistable对象
     * 返回值 MqttWireMessage - 具体子类
     */
    public static func createWireMessage(data: MqttPersistable): MqttWireMessage

    /*
     * 创建MqttWireMessage具体子类的静态方法
     * 参数 bytes - byte数组
     * 返回值 MqttWireMessage - 具体子类
     */
    public static func createWireMessage(bytes: Array<UInt8>): MqttWireMessage

    /*
     * 对number进行加密成数组
     * 参数 number - 待加密的Int64值
     * 返回值 Array<UInt8> - 加密后的UInt8数组
     */
    public static func encodeMBI(number: Int64): Array<UInt8> 

    /*
     * 对流中的信息进行解密
     * 参数 inputStream - 待解密的流
     * 返回值 MultiByteInteger - 解密后存入的MultiByteInteger对象
     */
    public static func readMBI(inputStream: InputStream): MultiByteInteger

    /*
     * 是否可取
     * 返回值 Bool - 是否可取
     */
    public func isRetryable(): Bool

    /*
     * 设置是否重复
     * 参数 duplicate - 是否重复
     */
    public func setDuplicate(duplicate: Bool): Unit

    /*
     * 对stringToEncode进行加密成数组
     * 参数 stringToEncode - 待解密的String
     * 返回值 Array<UInt8> - 加密后的UInt8数组
     */
    public static func encodeUTF8(stringToEncode: String): Array<UInt8>

    /*
     * 对流中的信息进行解密
     * 参数 inputStream - 待解密的流
     * 返回值 String - 解密后存入的String对象
     */
    public static func decodeUTF8(input: InputStream): String

    /*
     * 校验Int64是否在 0-268435455之间
     * 参数 value - 待校验的值
     */
    public static func validateVariableByteInt(value: Int64): Unit

    /*
     * 获取token
     * 返回值 MqttToken - 获取token
     */
    public func getToken(): MqttToken

    /*
     * 设置token
     * 参数 token - token
     */
    public func setToken(token: MqttToken): Unit 
}

public abstract class MqttConnect <: MqttWireMessage {
    /*
     * 对象初始化 客户端连接服务端
     * 参数 data - MqttConnect 报文初始化
     */
    public init(data: Array<UInt8>)

    /*
     * 对象初始化
     * 参数 clientId - 客户端id
     * 参数 mqttVersion - 版本
     * 参数 cleanSession - 是否清空会话
     * 参数 keepAliveInterval - 保存时长
     * 参数 userName - MqttConnect 用户名
     * 参数 password - MqttConnect 密码
     * 参数 willMessage - MqttConnect 消息
     * 参数 willDestination - 目的地
     */
    public init(
        clientId: String,
        mqttVersion: Int64,
        cleanSession: Bool,
        keepAliveInterval: Int64,
        userName: String,
        password: ?Array<UInt8>,
        willMessage: MqttMessage,
        willDestination: String
    )

    /*
     * toString
     * 返回值 String - toString
     */
    public func toString(): String

    /*
     * 是否清空会话
     * 返回值 Bool - 是否清空会话
     */
    public func isCleanSession(): Bool

    /*
     * 获取载荷信息
     * 返回值 Array<UInt8> - 载荷信息
     */
    public func getPayload(): Array<UInt8>

    /*
     * 信息id是否必须
     * 返回值 Bool - 信息id是否必须
     */
    public func isMessageIdRequired(): Bool

    /*
     * 获取key - "Con"
     * 返回值 String - key
     */
    public func getKey(): String
}

public class MqttUnsubscribe <: MqttWireMessage {
    /*
     * 对象初始化 客户端取消订阅请求
     * 参数 names - String数组
     */
    public init(names: Array<String>)

    /*
     * 对象初始化 客户端取消订阅请求
     * 参数 data - UInt8数组
     */
    public init(data: Array<UInt8>)

    /*
     * toString
     * 返回值 String - toString
     */
    public func toString(): String

    /*
     * 获取载荷信息
     * 返回值 Array<UInt8> - 载荷信息
     */
    public func getPayload(): Array<UInt8>

    /*
     * 是否可取
     * 返回值 Bool - 是否可取
     */
    public func isRetryable(): Bool
}

public class MqttPingReq <: MqttWireMessage {
    /*
     * 对象初始化 心跳请求
     */
    public init() 

    /*
     * 设置信息id是否必须
     * 返回值 Bool - 是否必须
     */
    public func isMessageIdRequired(): Bool 

    /*
     * 获取key - "Ping"
     * 返回值 String - key
     */
    public func getKey(): String
}

public class MqttSubscribe <: MqttWireMessage {
    /*
     * 对象初始化 客户端订阅请求
     * 参数 data - UInt8数组
     */
    public init(data: Array<UInt8>)

    /*
     * 对象初始化 客户端订阅请求
     * 参数 names - String数组
     * 参数 qos - Int64数组
     */
    public init(names: Array<String>, qos: Array<Int64>)

    /*
     * toString
     * 返回值 String - toString
     */
    public func toString(): String

    /*
     * 获取载荷信息
     * 返回值 Array<UInt8> - 载荷信息
     */
    public func getPayload(): Array<UInt8>

    /*
     * 是否可取
     * 返回值 Bool - 是否可取
     */
    public func isRetryable(): Bool
}

public class MqttDisconnect <: MqttWireMessage {
    /*
     * 对象初始化 客户端断开连接
     */
    public init() 

    /*
     * 设置信息id是否必须
     * 返回值 Bool - 是否必须
     */
    public func isMessageIdRequired(): Bool 

    /*
     * 获取key - "Disc"
     * 返回值 String - key
     */
    public func getKey(): String
}
```
#### 3.2 MqttPersistableWireMessage
##### 3.2.1 主要接口
```cangjie

public abstract class MqttPersistableWireMessage <: MqttWireMessage & MqttPersistable {
    /*
     * 对象初始化
     * 参数 typeT message类型
     */
    public init(typeT: UInt8)

    /*
     * 获取头信息
     * 返回值 Array<UInt8> - 头信息
     */
    public func getHeaderBytes(): Array<UInt8>

    /*
     * 获取头信息的长度
     * 返回值 Int64 - 头信息的长度
     */
    public func getHeaderLength(): Int64

    /*
     * 获取头信息的偏移值
     * 返回值 Int64 - 头信息的偏移值
     */
    public func getHeaderOffset(): Int64

    /*
     * 获取负载信息
     * 返回值 Array<UInt8> - 负载信息
     */
    public func getPayloadBytes(): Array<UInt8>

    /*
     * 获取负载信息的长度
     * 返回值 Int64 - 负载信息的长度
     */
    public func getPayloadLength(): Int64

    /*
     * 获取负载信息的偏移值
     * 返回值 Int64 - 负载信息的偏移值
     */
    public func getPayloadOffset(): Int64
}

public class MqttPublish <: MqttPersistableWireMessage {
    /*
     * 对象初始化 发布消息
     * 参数 name 消息名称
     * 参数 message 消息内容
     */
    public init(name: String, message: MqttMessage)

    /*
     * 对象初始化 发布消息
     * 参数 info 消息名称-UInt8
     * 参数 data  Array<UInt8>-消息内容
     */
    public init(info: UInt8, data: Array<UInt8>)

    /*
     * toString
     * 返回值 String - toString
     */
    public open func toString(): String

    /*
     * 获取话题名称
     * 返回值 String - 话题名称
     */
    public func getTopicName(): String

    /*
     * 获取消息正文
     * 返回值 MqttMessage - 消息正文
     */
    public func getMessage(): MqttMessage

    /*
     * 获取负载body
     * 返回值 Array<UInt8> - 负载body
     */
    public func getPayload(): Array<UInt8>

    /*
     * 获取负载信息的长度
     * 返回值 Int64 - 负载信息的长度
     */
    public func getPayloadLength(): Int64

    /*
     * 设置 mqtt message ID
     * 参数 msgId - message ID
     */
    public func setMessageId(msgId: Int64): Unit

    /*
     * 设置信息id是否必须
     * 返回值 Bool - 是否必须
     */
    public func isMessageIdRequired(): Bool
}

public class MqttPubRel <: MqttPersistableWireMessage {
    /*
     * 对象初始化 发布收到
     * 参数 pubRec MqttPubRec对象
     */
    public init(pubRec: MqttPubRec)

    /*
     * 对象初始化 发布收到
     * 参数 data  Array<UInt8>-消息内容
     */
    public init(data: Array<UInt8>)

    /*
     * toString
     * 返回值 String - toString
     */
    public open func toString(): String 

}
```
#### 3.3 MqttAck
##### 3.3.1 主要接口
```cangjie
public abstract class MqttAck <: MqttWireMessage {
    /*
     * 对象初始化
     * 参数 ackType - 确认字符
     */
    public init(ackType: UInt8)

    /*
     * toString
     * 返回值 String - toString
     */
    public open func toString(): String 
}

public class MqttConnack <: MqttAck {

    /*
     * 对象初始化
     * 参数 variableHeader - CONNACK报文初始化
     */
    public init(variableHeader: Array<UInt8>)

    /*
     * 获取返回值
     * 返回值 Int64 - 返回值
     */
    public func getReturnCode(): Int64

    /*
     * 设置信息id是否必须
     * 返回值 Bool - 是否必须
     */
    public func isMessageIdRequired(): Bool

    /*
     * 获取key
     * 返回值 String - key
     */
    public func getKey(): String

    /*
     * toString
     * 返回值 String - toString
     */
    public open func toString(): String 

    /*
     * 获取会话
     * 返回值 Bool - 会话
     */
    public func getSessionPresent(): Bool 
}

public class MqttPingResp <: MqttAck {
    /*
     * 对象初始化
     */
    public init()

    /*
     * 设置信息id是否必须
     * 返回值 Bool - 是否必须
     */
    public func isMessageIdRequired(): Bool 

    /*
     * 获取key
     * 返回值 String - key
     */
    public func getKey(): String
}

public class MqttPubAck <: MqttAck {
    /*
     * 对象初始化
     * 参数 data - MqttPubAck 报文初始化
     */
    public init(data: Array<UInt8>)

    /*
     * 对象初始化
     * 参数 publish - MqttPubAck 报文初始化
     */
    public init(publish: MqttPublish)

    /*
     * 对象初始化
     * 参数 messageId - MqttPubAck 报文初始化
     */
    public init(messageId: Int64)
}

public class MqttPubComp <: MqttAck {
    /*
     * 对象初始化
     * 参数 data - MqttPubComp 报文初始化
     */
    public init(data: Array<UInt8>)

    /*
     * 对象初始化
     * 参数 publish - MqttPubComp 报文初始化
     */
    public init(publish: MqttPublish)

    /*
     * 对象初始化
     * 参数 messageId - MqttPubComp 报文初始化
     */
    public init(messageId: Int64)
}

public class MqttPubRec <: MqttAck {
    /*
     * 对象初始化
     * 参数 data - MqttPubRec 报文初始化
     */
    public init(data: Array<UInt8>)

    /*
     * 对象初始化
     * 参数 publish - MqttPubRec 报文初始化
     */
    public init(publish: MqttPublish)

}

public class MqttSuback <: MqttAck {
    /*
     * 对象初始化
     * 参数 data - MqttSuback 报文初始化
     */
    public init(data: Array<UInt8>)

    /*
     * toString
     * 返回值 String - toString
     */
    public open func toString(): String 

    /*
     * 获取Qos等级
     * 返回值 Array<Int64> - Qos等级
     */
    public func getGrantedQos(): Array<Int64> 
}

public class MqttUnsubAck <: MqttAck {
    /*
     * 对象初始化
     * 参数 data - MqttUnsubAck 报文初始化
     */
    public init(data: Array<UInt8>)
}

```

#### 3.4 MqttMessage 消息
##### 3.4.1 主要接口
```cangjie
/**
 * MQTT 消息，包含负载和指定如何传递消息的选项。负载为字节数组
 */
public open class MqttMessage {
    /**
     * 构造函数
     */
    public init()
    /**
     * 构造函数
     * @param   payload - 消息负载
     */
    public init(payload: Array<UInt8>)
    /**
     * 验证qos值
     * @param qos  
     * @throw IllegalArgumentException 若qos非0/1/2
     */
    public static func validateQos(qos: Int64): Unit
    /**
     * 获取负载
     * @return 负载
     */
    public func getPayload(): Array<UInt8>
    /**
     * 清空负载
     * @throw IllegalStateException 若不可更改
     */
    public func clearPayload(): Unit
    /**
     * 设置负载
     * @param payload 负载
     * @throw IllegalStateException 若不可更改
     */
    public func setPayload(payload: Array<UInt8>)：Unit
    /**
     * 此消息是否应由服务器保留
     * @return true:应由服务器保留 false:否
     */
    public func isRetained(): Bool
    /**
     * 设置此消息是否应由服务器保留
     * @param retained true:应由服务器保留 false:否
     * @throw IllegalStateException 若不可更改
     */
    public func setRetained(retained: Bool)：Unit
    /**
     * 返回此消息的服务质量
     * @return 0/1/2
     */
    public func getQos(): Int64
    /**
     * 设置此消息的服务质量
     * @param  qos 
        0-消息最多只能传递一次(零次或一次)
        1-消息应至少传递一次(一次或多次) 默认
        2-消息应该传递一次。
     * @throw IllegalStateException 若不可更改
     */
    public func setQos(qos: Int64): Unit
    /**
     * toString
     * @return toString
     */
    public func toString(): String
    /**
     * 返回此消息是否可能是已接收消息的副本。这将只在从服务器接收到的消息上设置。
     * @param   dup true:可为副本
     */
    protected open func setDuplicate(dup: Bool): Unit
    /**
     * 返回此消息是否可能是已接收消息的副本。这将只在从服务器接收到的消息上设置。
     * @return true若此消息可能为副本
     */
    public func isDuplicate(): Bool
    /**
     * 设置消息id
     * @param messageId
     */
    public func setId(messageId: Int64): Unit
    /**
     * 获取消息id
     * @return messageid
     */
    public func getId(): Int64
}
/**
 * 从服务端接收的消息
 */
public class MqttReceivedMessage <: MqttMessage {
    public func setMessageId(msgId: Int64): Unit
    public func getMessageId(): Int64
    public func setDuplicate(value: Bool): Unit
}
```

