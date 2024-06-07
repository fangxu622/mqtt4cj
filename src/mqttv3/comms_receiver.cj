/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

class CommsReceiver {
    private static let CLASS_NAME: String = "CommsReceiver"

    private var log: Logger = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, CLASS_NAME)

    public static let MAX_STOPPED_STATE_TO_STOP_THREAD: Int64 = 300 // 30 seconds

    private var current_state: CommsReceiverState = CommsReceiverState.STOPPED

    private var target_state: CommsReceiverState = CommsReceiverState.STOPPED

    private let lifecycle = ReentrantMutex()

    private var threadName: String = ""

    private var receiverFuture: ?Future<Unit> = None

    private var clientState: ClientState

    private var clientComms: ClientComms

    private var input: MqttInputStream

    private var tokenStore: CommsTokenStore

    // deadlock check
    var safeStop = true

    public init(clientComms: ClientComms, clientState: ClientState, tokenStore: CommsTokenStore, input: InputStream) {
        this.input = MqttInputStream(clientState, input)
        this.clientComms = clientComms
        this.clientState = clientState
        this.tokenStore = tokenStore
        log.setResourceName(clientComms.getClient().getClientId())
    }

    /**
     * Starts up the Sender thread.
     * @param threadName the threadname
     * @param executorService used to execute the thread
     */
    public func start(threadName: String): Unit {
        this.threadName = threadName
        let methodName: String = "start"
        log.trace(CLASS_NAME, methodName, "855")
        synchronized(lifecycle) {
            if (current_state == CommsReceiverState.STOPPED && target_state == CommsReceiverState.STOPPED) {
                target_state = CommsReceiverState.RUNNING
                current_state = CommsReceiverState.RUNNING
                let future = spawn {
                    this.run()
                }
                receiverFuture = future
            }
        }

        var stoppedStateCounter: AtomicInt64 = AtomicInt64(0)
        while (!isRunning()) {
            try {
                sleep(Duration.millisecond * 100)
            } catch (e: Exception) {}
            if (current_state == CommsReceiverState.STOPPED) {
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

        synchronized(lifecycle) {
            // @TRACE 850=stopping
            log.trace(CLASS_NAME, methodName, "850")
            isRunning = this.isRunning()
            if (isRunning) {
                target_state = CommsReceiverState.STOPPED
            }
        }
        // This and the clause above will prevent a thread from waiting for itself.
        if (isRunning) {
            try {
                if (safeStop) {
                    receiverFuture?.cancel()
                    receiverFuture?.get(SHUTDOWN_TIMEOUT.toNanoseconds())
                }
            } catch (_) {}
        }
        // @TRACE 851=stopped
        log.trace(CLASS_NAME, methodName, "851")
    }

    private func run(): Unit {
        Thread.currentThread.name = threadName
        let methodName: String = "run"
        var token: ?MqttToken = None

        try {
            var my_target: CommsReceiverState
            synchronized(lifecycle) {
                my_target = target_state
            }
            while (my_target == CommsReceiverState.RUNNING) {
                try {
                    // @TRACE 852=network read message
                    log.trace(CLASS_NAME, methodName, "852")
                    synchronized(lifecycle) {
                        current_state = CommsReceiverState.RECEIVING
                    }
                    let message: ?MqttWireMessage = input.readMqttWireMessage()
                    synchronized(lifecycle) {
                        current_state = CommsReceiverState.RUNNING
                    }

                    // instanceof checks if message is null
                    if (message.isSome() && message.getOrThrow() is MqttAck) {
                        token = tokenStore.getToken(message.getOrThrow())
                        if (let Some(t) <- token) {
                            synchronized(t.monitor) {
                                // Ensure the notify processing is done under a lock on the token
                                // This ensures that the send processing can complete  before the
                                // receive processing starts! ( request and ack and ack processing
                                // can occur before request processing is complete if not!
                                clientState.notifyReceivedAck((message() as MqttAck)())
                            }
                        } else if (message.getOrThrow() is MqttPubRec || message.getOrThrow() is MqttPubComp ||
                            message.getOrThrow() is MqttPubAck) {
                            // This is an ack for a message we no longer have a ticket for.
                            // This probably means we already received this message and it's being send again
                            // because of timeouts, crashes, disconnects, restarts etc.
                            // It should be safe to ignore these unexpected messages.
                            log.trace(CLASS_NAME, methodName, "857")
                        } else {
                            // It its an ack and there is no token then something is not right.
                            // An ack should always have a token assoicated with it.
                            throw MqttException(MqttException.REASON_CODE_UNEXPECTED_ERROR)
                        }
                    } else {
                        if (message.isSome()) {
                            // A new message has arrived
                            clientState.notifyReceivedMsg(message.getOrThrow())
                        } else {
                            if (!clientComms.isConnected() && !clientComms.isConnecting()) {
                                throw IllegalStateException("Connection is lost.")
                            }
                        }
                    }
                } catch (ex: MqttException) {
                    // @TRACE 856=Stopping, MQttException
                    log.trace(CLASS_NAME, methodName, "856", None, ex)
                    synchronized(lifecycle) {
                        target_state = CommsReceiverState.STOPPED
                    }
                    // Token maybe null but that is handled in shutdown
                    this.safeStop = false
                    clientComms.shutdownConnection(token, ex)
                } catch (ioe: IOException | IllegalStateException | SocketException) {
                    // @TRACE 853=Stopping due to IOException
                    log.trace(CLASS_NAME, methodName, "853", None, ioe)
                    if (target_state != CommsReceiverState.STOPPED) {
                        synchronized(lifecycle) {
                            target_state = CommsReceiverState.STOPPED
                        }
                        // An EOFException could be raised if the broker processes the
                        // DISCONNECT and ends the socket before we complete. As such,
                        // only shutdown the connection if we're not already shutting down.
                        if (!clientComms.isDisconnecting()) {
                            this.safeStop = false
                            clientComms.shutdownConnection(token,
                                MqttException(MqttException.REASON_CODE_CONNECTION_LOST, ioe))
                        }
                    }
                } finally {
                    synchronized(lifecycle) {
                        current_state = CommsReceiverState.RUNNING
                    }
                }
                synchronized(lifecycle) {
                    my_target = target_state
                }
            }
        } finally {
            synchronized(lifecycle) {
                current_state = CommsReceiverState.STOPPED
            }
        }

        // @TRACE 854=<
        log.trace(CLASS_NAME, methodName, "854")
    }

    public func isRunning(): Bool {
        var result: Bool
        synchronized(lifecycle) {
            result = ((current_state == CommsReceiverState.RUNNING || current_state == CommsReceiverState.RECEIVING) &&
                target_state == CommsReceiverState.RUNNING)
        }
        return result
    }
}

enum CommsReceiverState {
    | STOPPED
    | RUNNING
    | STARTING
    | RECEIVING

    operator func ==(that: CommsReceiverState): Bool {
        match ((this, that)) {
            case (STOPPED, STOPPED) => true
            case (RUNNING, RUNNING) => true
            case (STARTING, STARTING) => true
            case (RECEIVING, RECEIVING) => true
            case _ => false
        }
    }

    operator func !=(that: CommsReceiverState): Bool {
        return !(this == that)
    }
}
