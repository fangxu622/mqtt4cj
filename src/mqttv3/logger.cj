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
