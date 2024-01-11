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

    /**
     * Initial method. Pass interal state of current client in.
     * @param  comms The core of the client, which holds the state information for pending and in-flight messages.
     */
    public func initialize(comms: ClientComms): Unit {
        this.comms = comms
        this.clientid = comms.getClient().getClientId()
        log.setResourceName(clientid())
    }

    /**
     * Start ping sender. It will be called after connection is success.
     */
    public func start(): Unit {
        let methodName = "start"

        // @Trace 659=start timer for client:{0}
        log.trace(CLASS_NAME, methodName, "659", [clientid])

        // Check ping after first keep alive interval.
        timer = Timer(start: comms().getKeepAlive(), task: { => run()})
    }

    /**
     * Stop ping sender. It is called if there is any errors or connection shutdowns.
     */
    public func stop(): Unit {
        let methodName = "stop"
        // @Trace 661=stop
        log.trace(CLASS_NAME, methodName, "661")
        timer?.cancel()
    }

    /**
     * Schedule next ping in certain delay.
     * @param  delayInMilliseconds delay in milliseconds.
     */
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
