/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */

package mqttv3

public class LoggerFactory {
    private static let CLASS_NAME: String = "LoggerFactory"
    private static var overrideloggerClassName: String = ""
    private static var MqttLoggerClassName: String = "MqttLogger"

    public static func getLogger(messageCatalogName: HashMap<String, String>, loggerID: String): Logger {
        var logger: Logger = getLogger(messageCatalogName, loggerID, "")
        return logger
    }

    private static func getLogger(messageCatalog: HashMap<String, String>, loggerID: String, resourceName: String): Logger {
        var logger: Logger
        var logClass: MqttLogger = MqttLogger()
        logger = logClass
        logger.initialise(messageCatalog, loggerID, resourceName)
        return logger
    }
}
