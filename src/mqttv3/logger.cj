/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

public interface Logger {
    static prop OFF: Int64 {
        get() {
            return 1
        }
    }

    static prop ERROR: Int64 {
        get() {
            return 2
        }
    }

    static prop WARN: Int64 {
        get() {
            return 3
        }
    }

    static prop INFO: Int64 {
        get() {
            return 4
        }
    }

    static prop DEBUG: Int64 {
        get() {
            return 5
        }
    }

    static prop TRACE: Int64 {
        get() {
            return 6
        }
    }

    static prop ALL: Int64 {
        get() {
            return 7
        }
    }

    mut prop level: LogLevel

    func setOutput(output: OutputStream): Unit

    func initialise(messageCatalog: HashMap<String, String>, loggerID: String, resourceName: String): Unit

    func setResourceName(logContext: String): Unit

    func isLoggable(level: Int64): Bool

    func off(sourceClass: String, sourceMethod: String, msg: String): Unit

    func off(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    func off(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    func error(sourceClass: String, sourceMethod: String, msg: String): Unit

    func error(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    func error(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    func warn(sourceClass: String, sourceMethod: String, msg: String): Unit

    func warn(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    func warn(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    func info(sourceClass: String, sourceMethod: String, msg: String): Unit

    func info(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    func info(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    func debug(sourceClass: String, sourceMethod: String, msg: String): Unit

    func debug(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    func debug(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    func trace(sourceClass: String, sourceMethod: String, msg: String): Unit

    func trace(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    func trace(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    func all(sourceClass: String, sourceMethod: String, msg: String): Unit

    func all(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit

    func all(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>, thrown: Exception): Unit

    func formatMessage(msg: String, inserts: ?Array<ToString>): String
}

public class MqttLogger <: Logger {
    private var julLogger: SimpleLogger = SimpleLogger()
    private var logMessageCatalog: HashMap<String, String> = HashMap<String, String>()
    private var traceMessageCatalog: HashMap<String, String> = HashMap<String, String>()
    private var catalogID = ""
    private var resourceName = ""
    private var loggerName = ""
    public mut prop level: LogLevel {
        get() {
            return julLogger.level
        }
        set(level) {
            julLogger.level = level
        }
    }

    public func setOutput(output: OutputStream): Unit {
        julLogger.setOutput(output)
    }

    public func initialise(logMsgCatalog: HashMap<String, String>, loggerID: String, resourceContext: String): Unit {
        this.traceMessageCatalog = logMessageCatalog
        this.resourceName = resourceContext
        loggerName = loggerID
        this.logMessageCatalog = logMsgCatalog
        this.traceMessageCatalog = logMsgCatalog
        this.catalogID = logMessageCatalog.get("0").getOrThrow()
    }

    public func setResourceName(logContext: String): Unit {
        this.resourceName = logContext
    }

    public func isLoggable(level: Int64): Bool {
        return julLogger.level >= mapJULLevel(level)
    }

    public static func mapJULLevel(level: Int64): LogLevel {
        var julLevel: LogLevel
        match (level) {
            case 1 => julLevel = LogLevel.OFF
            case 2 => julLevel = LogLevel.ERROR
            case 3 => julLevel = LogLevel.WARN
            case 4 => julLevel = LogLevel.INFO
            case 5 => julLevel = LogLevel.DEBUG
            case 6 => julLevel = LogLevel.TRACE
            case 7 => julLevel = LogLevel.ALL
            case _ => throw MqttException(
                MqttException.REASON_CODE_UNEXPECTED_ERROR,
                IllegalArgumentException("Invalid logger level")
            )
        }
        return julLevel
    }

    public func off(sourceClass: String, sourceMethod: String, msg: String): Unit {
        log(OFF, sourceClass, sourceMethod, msg, None, None)
    }

    public func off(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit {
        log(OFF, sourceClass, sourceMethod, msg, inserts, None)
    }

    public func off(
        sourceClass: String,
        sourceMethod: String,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: Exception
    ): Unit {
        log(OFF, sourceClass, sourceMethod, msg, inserts, thrown)
    }

    public func error(sourceClass: String, sourceMethod: String, msg: String): Unit {
        log(ERROR, sourceClass, sourceMethod, msg, None, None)
    }

    public func error(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit {
        log(ERROR, sourceClass, sourceMethod, msg, inserts, None)
    }

    public func error(
        sourceClass: String,
        sourceMethod: String,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: Exception
    ): Unit {
        log(ERROR, sourceClass, sourceMethod, msg, inserts, thrown)
    }

    public func warn(sourceClass: String, sourceMethod: String, msg: String): Unit {
        log(WARN, sourceClass, sourceMethod, msg, None, None)
    }

    public func warn(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit {
        log(WARN, sourceClass, sourceMethod, msg, inserts, None)
    }

    public func warn(
        sourceClass: String,
        sourceMethod: String,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: Exception
    ): Unit {
        log(WARN, sourceClass, sourceMethod, msg, inserts, thrown)
    }

    public func info(sourceClass: String, sourceMethod: String, msg: String): Unit {
        log(INFO, sourceClass, sourceMethod, msg, None, None)
    }

    public func info(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit {
        log(INFO, sourceClass, sourceMethod, msg, inserts, None)
    }

    public func info(
        sourceClass: String,
        sourceMethod: String,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: Exception
    ): Unit {
        log(INFO, sourceClass, sourceMethod, msg, inserts, thrown)
    }

    public func debug(sourceClass: String, sourceMethod: String, msg: String) {
        log(DEBUG, sourceClass, sourceMethod, msg, None, None)
    }

    public func debug(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit {
        log(DEBUG, sourceClass, sourceMethod, msg, inserts, None)
    }

    public func debug(
        sourceClass: String,
        sourceMethod: String,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: Exception
    ): Unit {
        log(DEBUG, sourceClass, sourceMethod, msg, inserts, thrown)
    }

    public func trace(sourceClass: String, sourceMethod: String, msg: String) {
        log(TRACE, sourceClass, sourceMethod, msg, None, None)
    }

    public func trace(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit {
        log(TRACE, sourceClass, sourceMethod, msg, inserts, None)
    }

    public func trace(
        sourceClass: String,
        sourceMethod: String,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: Exception
    ): Unit {
        log(TRACE, sourceClass, sourceMethod, msg, inserts, thrown)
    }

    public func all(sourceClass: String, sourceMethod: String, msg: String) {
        log(ALL, sourceClass, sourceMethod, msg, None, None)
    }

    public func all(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit {
        log(ALL, sourceClass, sourceMethod, msg, inserts, None)
    }

    public func all(
        sourceClass: String,
        sourceMethod: String,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: Exception
    ): Unit {
        log(ALL, sourceClass, sourceMethod, msg, inserts, thrown)
    }

    public func log(
        level: Int64,
        sourceClass: String,
        sourceMethod: String,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: ?Exception
    ): Unit {
        let julLevel: LogLevel = mapJULLevel(level)
        if (isLoggable(level)) {
            logToMqtt(
                julLevel,
                sourceClass,
                sourceMethod,
                this.traceMessageCatalog,
                msg,
                inserts,
                thrown
            )
        }
    }

    private func logToMqtt(
        julLevel: LogLevel,
        sourceClass: String,
        sourceMethod: String,
        messageCatalog: HashMap<String, String>,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: ?Exception
    ): Unit {
        var formattedWithArgs: String = msg
        if (!msg.contains("=====")) {
            formattedWithArgs = messageFormate(getResourceMessage(messageCatalog, msg), inserts)
        }
        var logRecord: String = ""
        var exception: String = getStackTrace(thrown)
        //INFO	 23-11-23  16:56:56.0036 	sourceClass 	 sourceMethod           	1	resourceName : formattedWithArgs
        logRecord = "${sourceClass}  ${sourceMethod}  ${Thread.currentThread.id}  ${resourceName}  ${formattedWithArgs}${exception}"
        try {
            julLogger.log(julLevel, logRecord)
        } catch (_) {
            try {
                julLogger.flush()
                julLogger.log(julLevel, logRecord)
            } catch (_) {
                julLogger.error(logRecord)
            }
        }
    }

    private func getStackTrace(thrown: ?Exception): String {
        var res: String = ""
        match (thrown) {
            case None => return res
            case Some(v) =>
                res = "\n${v.toString()}\n"
                var arr = v.getStackTrace()
                for (line in arr) {
                    res += "      at ${line.declaringClass}.${line.methodName}(${line.fileName}:${line.lineNumber})\n"
                }
                return res
        }
    }

    private func messageFormate(src: String, inserts: ?Array<ToString>): String {
        var i: Int64 = 0
        var res: String = src
        match (inserts) {
            case None => return src
            case Some(v) =>
                while (v.size > i) {
                    if (src.contains("{${i}}")) {
                        res = res.replace("{${i}}", v[i].toString())
                        i++
                    } else {
                        return res
                    }
                }
                return res
        }
    }

    private func getResourceMessage(messageCatalog: HashMap<String, String>, msg: String): String {
        return messageCatalog.get(msg) ?? msg
    }

    public func formatMessage(msg: String, _: ?Array<ToString>): String {
        var formatString: String
        try {
            formatString = logMessageCatalog.get(msg).getOrThrow()
        } catch (e: NoneValueException) {
            formatString = msg
        }
        return formatString
    }
}

let LOG_LEVEL = {
     => try {
        MqttLogger.mapJULLevel(Int64.parse(getEnv("LOGLEVEL") ?? "4"))
    } catch (_) {
        INFO
    }
}()

public class LoggerFactory {
    private static let CLASS_NAME: String = "LoggerFactory"
    private static var overrideloggerClassName: String = ""
    private static var MqttLoggerClassName: String = "MqttLogger"

    public static func getLogger(messageCatalogName: HashMap<String, String>, loggerID: String): Logger {
        var logger: Logger = getLogger(messageCatalogName, loggerID, "None")
        return logger
    }

    private static func getLogger(
        messageCatalog: HashMap<String, String>,
        loggerID: String,
        resourceName: String,
        level!: LogLevel = LOG_LEVEL
    ): Logger {
        let logger: Logger = MqttLogger()
        logger.initialise(messageCatalog, loggerID, resourceName)
        logger.level = level
        return logger
    }
}
