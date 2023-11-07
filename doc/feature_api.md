# mqtt4cj 库

### 介绍

MQTT（Message Queuing Telemetry Transport，消息队列遥测传输协议），用极少的代码和有限的带宽，为连接远程设备提供实时可靠的消息服务

### 1 工具类

前置条件：NA 

场景：
1. 提供日志等使用工具。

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
