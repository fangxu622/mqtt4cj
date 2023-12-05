/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

public class CommsSender {
    private static let CLASS_NAME: String = "CommsSender"

    private var log: Logger = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, CLASS_NAME)

    public static let MAX_STOPPED_STATE_TO_STOP_THREAD: Int64 = 300 // 30 seconds

    private var current_state: CommsSenderState = CommsSenderState.STOPPED

    private var target_state: CommsSenderState = CommsSenderState.STOPPED

    private let lifecycle = ReentrantMutex()

    private var threadName: String = ""

    private var senderFuture: ?Future<Unit> = None

    private var clientState: ClientState

    private var output: MqttOutputStream

    private var clientComms: ClientComms

    private var tokenStore: CommsTokenStore

    public init(clientComms: ClientComms, clientState: ClientState, tokenStore: CommsTokenStore, output: OutputStream) {
        this.output = MqttOutputStream(clientState, output)
        this.clientComms = clientComms
        this.clientState = clientState
        this.tokenStore = tokenStore
        //log.setResourceName(clientComms.getClient().getClientId())
    }

    /**
     * Starts up the Sender thread.
     * @param threadName the threadname
     * @param executorService used to execute the thread
     */
    public func start(threadName: String): Unit {
        this.threadName = threadName
        synchronized(lifecycle) {
            if (current_state == CommsSenderState.STOPPED && target_state == CommsSenderState.STOPPED) {
                target_state = CommsSenderState.RUNNING
                current_state = CommsSenderState.RUNNING
                senderFuture = Option.Some(
                    spawn {
                        this.run()
                    }
                )
            }
        }

        var stoppedStateCounter: AtomicInt64 = AtomicInt64(0)
        while (!isRunning()) {
            try {
                sleep(Duration.millisecond * 100)
            } catch (e: Exception) {}
            if (current_state == CommsSenderState.STOPPED) {
                if (stoppedStateCounter.fetchAdd(1) > MAX_STOPPED_STATE_TO_STOP_THREAD - 1) {
                    break
                }
            } else {
                stoppedStateCounter.store(0)
            }
        }
    }

    /**
     * Stops the Sender's thread.  This call will block.
     */
    public func stop(): Unit {
        let methodName: String = "stop"
        var isRunning: Bool

        if (!this.isRunning()) {
            return
        }

        synchronized(lifecycle) {
            // @TRACE 800=stopping sender
            log.trace(CLASS_NAME, methodName, "800")
            isRunning = this.isRunning()
            if (isRunning) {
                target_state = CommsSenderState.STOPPED
                //clientState.notifyQueueLock()
            }
        }
        // This and the clause above will prevent a thread from waiting for itself.
        if (isRunning) {
            if (senderFuture.isSome() && senderFuture().thread != Thread.currentThread) {
                try {
                    senderFuture?.cancel()
                    senderFuture?.get(SHUTDOWN_TIMEOUT.toNanoseconds())
                } catch (_) {}
            }
        }
        // @TRACE 801=stopped
        log.trace(CLASS_NAME, methodName, "801")
    }

    public func run(): Unit {
        Thread.currentThread.name = threadName
        let methodName: String = "run"
        var message: ?MqttWireMessage = None

        try {
            var my_target: CommsSenderState
            synchronized(lifecycle) {
                my_target = target_state
            }
            while (my_target == CommsSenderState.RUNNING) {
                try {
                    message = clientState.get()
                    if (message.isSome()) {
                        // @TRACE 802=network send key={0} msg={1}
                        log.trace(CLASS_NAME, methodName, "802", [message.getOrThrow().getKey()])

                        if (message.getOrThrow() is MqttAck) {
                            output.write(message.getOrThrow())
                            output.flush()
                        } else {
                            var token: ?MqttToken = tokenStore.getToken(message.getOrThrow())
                            if (token.isNone()) {
                                token = tokenStore.getToken(message.getOrThrow())
                            }
                            // While quiescing the tokenstore can be cleared so need
                            // to check for null for the case where clear occurs
                            // while trying to send a message.
                            if (let Some(t) <- token) {
                                synchronized(t.monitor) {
                                    output.write(message.getOrThrow())
                                    try {
                                        output.flush()
                                    } catch (ex: IOException | IllegalStateException) {
                                        // The flush has been seen to fail on disconnect of a SSL socket
                                        // as disconnect is in progress this should not be treated as an error
                                        if (!(message.getOrThrow() is MqttDisconnect)) {
                                            throw ex
                                        }
                                    }
                                    //log.debug(CLASS_NAME, methodName, "message.token ${message} ${message?.token}")
                                    //clientState.notifySent(message.getOrThrow())
                                }
                            }
                        }
                    } else { // null message
                        // @TRACE 803=get message returned null, stopping}
                        log.trace(CLASS_NAME, methodName, "803")
                        synchronized(lifecycle) {
                            target_state = CommsSenderState.STOPPED
                        }
                    }
                } catch (me: MqttException) {
                    handleRunException(message.getOrThrow(), me)
                } catch (ex: Exception) {
                    handleRunException(message.getOrThrow(), ex)
                }
                synchronized(lifecycle) {
                    my_target = target_state
                }
            } // end while
        } finally {
            synchronized(lifecycle) {
                current_state = CommsSenderState.STOPPED
            }
        }

        // @TRACE 805=<
        log.trace(CLASS_NAME, methodName, "805")
    }

    private func handleRunException(_: MqttWireMessage, ex: Exception) {
        let methodName: String = "handleRunException"
        // @TRACE 804=exception
        log.trace(CLASS_NAME, methodName, "804", None, ex)
        var mex: MqttException
        if (!(ex is MqttException)) {
            mex = MqttException(MqttException.REASON_CODE_CONNECTION_LOST, ex)
        } else {
            mex = (ex as MqttException).getOrThrow()
        }
        synchronized(lifecycle) {
            target_state = CommsSenderState.STOPPED
        }
        clientComms.shutdownConnection(None, mex)
    }

    public func isRunning(): Bool {
        var result: Bool
        synchronized(lifecycle) {
            result = (current_state == CommsSenderState.RUNNING && target_state == CommsSenderState.RUNNING)
        }
        return result
    }
}

enum CommsSenderState {
    | STOPPED
    | RUNNING
    | STARTING

    operator func ==(that: CommsSenderState): Bool {
        match ((this, that)) {
            case (STOPPED, STOPPED) => true
            case (RUNNING, RUNNING) => true
            case (STARTING, STARTING) => true
            case _ => false
        }
    }
}
