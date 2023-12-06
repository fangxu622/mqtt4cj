/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

public interface MqttPingSender {

    /**
     * Initial method. Pass interal state of current client in.
     * @param  comms The core of the client, which holds the state information for pending and in-flight messages.
     */
    func initialize(comms: ClientComms): Unit

    /**
     * Start ping sender. It will be called after connection is success.
     */
    func start(): Unit

    /**
     * Stop ping sender. It is called if there is any errors or connection shutdowns.
     */
    func stop(): Unit

    /**
     * Schedule next ping in certain delay.
     * @param  delayInMilliseconds delay in milliseconds.
     */
    func schedule(delay: Duration): Unit
}

public class ScheduledExecutorPingSender <: MqttPingSender {
    private static let CLASS_NAME: String = "ScheduledExecutorPingSender"
    private let log: Logger = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, CLASS_NAME)

    private var comms: ?ClientComms = None
    private var timer: ?Timer = None
    private var clientid: String = ""

    public func initialize(comms: ClientComms): Unit {
        this.comms = comms
        clientid = "comms.getClient().getClientId()"
    }

    public func start(): Unit {
        let methodName: String = "start"

        // @Trace 659=start timer for client:{0}
        log.trace(CLASS_NAME, methodName, "659", [clientid])
        // Check ping after first keep alive interval.
        schedule(comms.getOrThrow().getKeepAlive())
    }

    public func stop(): Unit {
        let methodName: String = "stop"
        // @Trace 661=stop
        log.trace(CLASS_NAME, methodName, "661")
        timer?.cancel()
    }

    public func schedule(delay: Duration): Unit {
        this.timer = Timer(start: delay, task: this.run)
    }

    func run() {
        let originalThreadName = Thread.currentThread.name
        Thread.currentThread.name = "MQTT Ping: " + clientid
        // @Trace 660=Check schedule at {0}
        log.trace(CLASS_NAME, "PingTask.run", "660", [DateTime.now()])
        comms().checkForActivity()
        Thread.currentThread.name = originalThreadName
    }
}

/**
 * Default ping sender implementation
 *
 * This class implements the MqttPingSender pinger interface
 * allowing applications to send ping packet to server every keep alive interval.
 *
 * @see MqttPingSender
 */
public class TimerPingSender <: MqttPingSender {
    private static let CLASS_NAME: String = "TimerPingSender"
    private let log: Logger = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, CLASS_NAME)

    private var comms: ?ClientComms = None
    private var clientid: ?String = None
    private var timer: ?Timer = None

    public func initialize(comms: ClientComms): Unit {
        this.comms = comms
        this.clientid = "comms.getClient().getClientId()"
        log.setResourceName(clientid())
    }

    public func start(): Unit {
        let methodName = "start"

        // @Trace 659=start timer for client:{0}
        log.trace(CLASS_NAME, methodName, "659", [clientid])

        // Check ping after first keep alive interval.
        timer = Timer(start: comms().getKeepAlive(), task: { => run()})
    }

    public func stop(): Unit {
        let methodName = "stop"
        // @Trace 661=stop
        log.trace(CLASS_NAME, methodName, "661")
        timer?.cancel()
    }

    public func schedule(delay: Duration): Unit {
        timer = Timer(start: delay, task: this.run)
    }

    func run(): Unit {
        let methodName = "PingTask.run"
        // @Trace 660=Check schedule at {0}
        log.trace(CLASS_NAME, methodName, "660", [DateTime.now()])
        comms?.checkForActivity()
    }
}
