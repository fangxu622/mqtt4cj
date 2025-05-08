/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights reserved.
 */
package mqtt4cj.mqttv3

public interface IMqttLogger {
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

public class MqttLogger <: IMqttLogger {
    private var julLogger = {
        =>
        let logger = getGlobalLogger([("", "")])
        // logger.level = LogLevel.INFO
        logger
    }()
    private var logMessageCatalog: HashMap<String, String> = HashMap<String, String>()
    private var traceMessageCatalog: HashMap<String, String> = HashMap<String, String>()
    private var catalogID = ""
    private var resourceName = ""
    private var loggerName = ""
    private var output: ?OutputStream = None
    private var _level: LogLevel = LogLevel.INFO
    private var _mqttLevel: Int = IMqttLogger.INFO
    public mut prop level: LogLevel {
        get() {
            return julLogger.level
        }
        set(level) {
            _mqttLevel = mapMqttLevel(level)
            _level = level
            julLogger.level = level
        }
    }

    public func setOutput(output: OutputStream): Unit {
        this.output = output
        let logger = SimpleLogger(output)
        logger.level = _level
        this.julLogger = logger
    }

    /**
     *
     * @param logMsgCatalog  The resource bundle associated with this logger
     * @param loggerID            The suffix for the loggerName (will be appeneded to org.eclipse.paho.client.mqttv3
     * @param resourceContext    A context for the logger e.g. clientID or appName...
     */
    public func initialise(logMsgCatalog: HashMap<String, String>, loggerID: String, resourceContext: String): Unit {
        this.traceMessageCatalog = logMessageCatalog
        this.resourceName = resourceContext
        loggerName = loggerID
        this.logMessageCatalog = logMsgCatalog
        this.traceMessageCatalog = logMsgCatalog
        this.catalogID = logMessageCatalog.get("0").getOrThrow()
    }

    /**
     * Set a name that can be used to provide context with each log record.
     * This overrides the value passed in on initialise
     * @param logContext The Log context name
     */
    public func setResourceName(logContext: String): Unit {
        this.resourceName = logContext
    }

    /**
     * Check if a message of the given level would actually be logged by this
     * logger. This check is based on the Loggers effective level, which may be
     * inherited from its parent.
     *
     * @param level
     *            a message logging level.
     * @return true if the given message level is currently being logged.
     */
    public func isLoggable(level: Int64): Bool {
        return _mqttLevel >= level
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
    public static func mapMqttLevel(level: LogLevel): Int64 {
        match (level) {
            case v where v == LogLevel.OFF => 1
            case v where v == LogLevel.ERROR => 2
            case v where v == LogLevel.WARN => 3
            case v where v == LogLevel.INFO => 4
            case v where v == LogLevel.DEBUG => 5
            case v where v == LogLevel.TRACE => 6
            case v where v == LogLevel.ALL => 7
            case _ => throw MqttException(
                MqttException.REASON_CODE_UNEXPECTED_ERROR,
                IllegalArgumentException("Invalid logger level")
            )
        }
    }

    /*
     * off log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     */
    public func off(sourceClass: String, sourceMethod: String, msg: String): Unit {
        log(OFF, sourceClass, sourceMethod, msg, None, None)
    }

    /*
     * off log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     * @param inserts - ?Array<ToString>
     */
    public func off(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit {
        log(OFF, sourceClass, sourceMethod, msg, inserts, None)
    }

    /*
     * off log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     * @param inserts - ?Array<ToString>
     * @param thrown - Exception
     */
    public func off(
        sourceClass: String,
        sourceMethod: String,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: Exception
    ): Unit {
        log(OFF, sourceClass, sourceMethod, msg, inserts, thrown)
    }

    /*
     * error log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     */
    public func error(sourceClass: String, sourceMethod: String, msg: String): Unit {
        log(ERROR, sourceClass, sourceMethod, msg, None, None)
    }

    /*
     * error log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     * @param inserts - ?Array<ToString>
     */
    public func error(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit {
        log(ERROR, sourceClass, sourceMethod, msg, inserts, None)
    }

    /*
     * error log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     * @param inserts - ?Array<ToString>
     * @param thrown - Exception
     */
    public func error(
        sourceClass: String,
        sourceMethod: String,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: Exception
    ): Unit {
        log(ERROR, sourceClass, sourceMethod, msg, inserts, thrown)
    }

    /*
     * warn log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     */
    public func warn(sourceClass: String, sourceMethod: String, msg: String): Unit {
        log(WARN, sourceClass, sourceMethod, msg, None, None)
    }

    /*
     * warn log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     * @param inserts - ?Array<ToString>
     */
    public func warn(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit {
        log(WARN, sourceClass, sourceMethod, msg, inserts, None)
    }

    /*
     * warn log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     * @param inserts - ?Array<ToString>
     * @param thrown - Exception
     */
    public func warn(
        sourceClass: String,
        sourceMethod: String,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: Exception
    ): Unit {
        log(WARN, sourceClass, sourceMethod, msg, inserts, thrown)
    }

    /*
     * info log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     */
    public func info(sourceClass: String, sourceMethod: String, msg: String): Unit {
        log(INFO, sourceClass, sourceMethod, msg, None, None)
    }

    /*
     * info log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     * @param inserts - ?Array<ToString>
     */
    public func info(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit {
        log(INFO, sourceClass, sourceMethod, msg, inserts, None)
    }

    /*
     * info log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     * @param inserts - ?Array<ToString>
     * @param thrown - Exception
     */
    public func info(
        sourceClass: String,
        sourceMethod: String,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: Exception
    ): Unit {
        log(INFO, sourceClass, sourceMethod, msg, inserts, thrown)
    }

    /*
     * debug log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     */
    public func debug(sourceClass: String, sourceMethod: String, msg: String) {
        log(DEBUG, sourceClass, sourceMethod, msg, None, None)
    }

    /*
     * debug log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     * @param inserts - ?Array<ToString>
     */
    public func debug(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit {
        log(DEBUG, sourceClass, sourceMethod, msg, inserts, None)
    }

    /*
     * debug log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     * @param inserts - ?Array<ToString>
     * @param thrown - Exception
     */
    public func debug(
        sourceClass: String,
        sourceMethod: String,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: Exception
    ): Unit {
        log(DEBUG, sourceClass, sourceMethod, msg, inserts, thrown)
    }

    /*
     * trace log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     */
    public func trace(sourceClass: String, sourceMethod: String, msg: String) {
        log(TRACE, sourceClass, sourceMethod, msg, None, None)
    }

    /*
     * trace log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     * @param inserts - ?Array<ToString>
     */
    public func trace(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit {
        log(TRACE, sourceClass, sourceMethod, msg, inserts, None)
    }

    /*
     * trace log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     * @param inserts - ?Array<ToString>
     * @param thrown - Exception
     */
    public func trace(
        sourceClass: String,
        sourceMethod: String,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: Exception
    ): Unit {
        log(TRACE, sourceClass, sourceMethod, msg, inserts, thrown)
    }

    /*
     * all log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     */
    public func all(sourceClass: String, sourceMethod: String, msg: String) {
        log(ALL, sourceClass, sourceMethod, msg, None, None)
    }

    /*
     * all log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     * @param inserts - ?Array<ToString>
     */
    public func all(sourceClass: String, sourceMethod: String, msg: String, inserts: ?Array<ToString>): Unit {
        log(ALL, sourceClass, sourceMethod, msg, inserts, None)
    }

    /*
     * all log
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     * @param inserts - ?Array<ToString>
     * @param thrown - Exception
     */
    public func all(
        sourceClass: String,
        sourceMethod: String,
        msg: String,
        inserts: ?Array<ToString>,
        thrown: Exception
    ): Unit {
        log(ALL, sourceClass, sourceMethod, msg, inserts, thrown)
    }

    /*
     * Log a message, specifying source class and method, with an array of
     * object arguments and a throwable, if the logger is currently enabled for
     * the given message level.
     * @param level - Int64
     * @param sourceClass - String
     * @param sourceMethod - String
     * @param msg - String
     * @param inserts - ?Array<ToString>
     * @param thrown - ?Exception
     */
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
        //INFO     23-11-23  16:56:56.0036     sourceClass      sourceMethod               1    resourceName : formattedWithArgs
        logRecord = "${sourceClass}  ${sourceMethod}  ${Thread.currentThread.id}  ${resourceName}  ${formattedWithArgs}${exception}"
        try {
            julLogger.log(julLevel, logRecord)
        } catch (_) {
            try {
                output?.flush()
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

    /**
     * Format a log message without causing it to be written to the log.
     *
     * @param msg
     *            The key in the message localization catalog for the message or
     *            the actual message itself. During formatting, if the logger
     *            has a mapping for the msg string, then the msg string is
     *            replaced by the localized value. Otherwise the original msg
     *            string is used. The formatter uses java.text.MessageFormat
     *            style formatting to format parameters, so for example a format
     *            string "{0} {1}" would format two inserts into the message.
     * @param inserts
     *            Array of parameters to the message.
     * @return The formatted message for the current locale.
     */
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
        MqttLogger.mapJULLevel(Int64.parse(Process.current.getEnv("LOGLEVEL") ?? "4"))
    } catch (_) {
        LogLevel.INFO
    }
}()

public type MqttLogLevel = Int

public class LoggerFactory {
    // private static let CLASS_NAME: String = "LoggerFactory"
    // private static var MqttLoggerClassName: String = "MqttLogger"

    /**
     * Find or create a logger for a named package/class.
     * If a logger has already been created with the given name
     * it is returned. Otherwise a new logger is created. By default a logger
     * that uses java.util.logging will be returned.
     *
     * @param messageCatalogName the resource bundle containing the logging messages.
     * @param loggerID  unique name to identify this logger.
     * @return a suitable Logger.
     */
    public static func getLogger(messageCatalogName: HashMap<String, String>, loggerID: String): IMqttLogger {
        var logger: IMqttLogger = getLogger(messageCatalogName, loggerID, "None")
        return logger
    }

    private static func getLogger(
        messageCatalog: HashMap<String, String>,
        loggerID: String,
        resourceName: String,
        level!: LogLevel = LOG_LEVEL
    ): IMqttLogger {
        let logger: IMqttLogger = MqttLogger()
        logger.initialise(messageCatalog, loggerID, resourceName)
        // logger.level = level
        return logger
    }
}
