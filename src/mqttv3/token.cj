/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights reserved.
 */
package mqtt4cj.mqttv3

public open class Token <: ToString {
    private static let CLASS_NAME: String = "Token"
    private let log: IMqttLogger = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, CLASS_NAME)
    private let responseLock: Mutex = Mutex()
    private let responseLockCondition = responseLock.condition()
    private let tokenSentLock: Mutex = Mutex()
    private let tokenSentLockCondition = tokenSentLock.condition()
    protected var message: ?MqttMessage = None
    private var completed: Bool = false // volatile
    private var pendingComplete: Bool = false
    private var sent: Bool = false
    private var response: ?MqttWireMessage = None
    private var exception: ?MqttException = None
    private var topics: ?Array<String> = None
    private var key: ?String = None
    private var client: ?IMqttAsyncClient = None
    private var callback: ?IMqttActionListener = None
    private var userContext: ?Any = None
    private var messageID: Int64 = 0
    private var notified: Bool = false

    public init(logContext: String) {
        log.setResourceName(logContext)
    }

    public func getMessageID(): Int64 {
        return messageID
    }

    public func setMessageID(messageID: Int64): Unit {
        this.messageID = messageID
    }
    /*
     * @throws MqttException
     */
    public func checkResult(): Bool {
        if (getException().isSome()) {
            throw getException()()
        }
        return true
    }

    public func getException(): ?MqttException {
        return exception
    }

    public func setException(exception: ?MqttException): Unit {
        synchronized(responseLock) {
            this.exception = exception
        }
    }

    public func isComplete(): Bool {
        return completed
    }

    protected func isCompletePending(): Bool {
        return pendingComplete
    }

    protected func isInUse(): Bool {
        return getClient().isSome() && !isComplete()
    }

    public func getActionCallback(): ?IMqttActionListener {
        return callback
    }

    public func setActionCallback(listener: ?IMqttActionListener): Unit {
        this.callback = listener
    }

    /**
     * @throws MqttException
     */
    public func waitForCompletion(): Unit {
        waitForCompletion(None)
    }

    /**
     * @throws MqttException
     */
    public func waitForCompletion(timeout: ?Duration): Unit {
        let methodName = "waitForCompletion"
        // @TRACE 407=key={0} wait max={1} token={2}
        log.trace(CLASS_NAME, methodName, "407", [getKey(), timeout, this])

        let resp: ?MqttWireMessage = waitForResponse(timeout)
        if (resp.isNone() && !completed) {
            // @TRACE 406=key={0} timed out token={1}
            log.trace(CLASS_NAME, methodName, "406", [getKey(), this])
            exception = MqttException(MqttException.REASON_CODE_CLIENT_TIMEOUT)
            throw exception()
        }
        checkResult()
    }

    /**
     * Waits for the message delivery to complete, but doesn't throw an exception in the case of a NACK.
     * It does still throw an exception if something else goes wrong (e.g. an IOException).
     * This is used for packets like CONNECT, which have useful information in the ACK that needs to be accessed.
     *
     * @return the MqttWireMessage
     * @throws if:MqttException there is an error whilst waiting for the response
     */
    protected func waitForResponse(): ?MqttWireMessage {
        return waitForResponse(None)
    }

    protected func waitForResponse(timeout: ?Duration): ?MqttWireMessage {
        let methodName = "waitForResponse"
        synchronized(responseLock) {
            // @TRACE 400=>key={0} timeout={1} sent={2} completed={3} hasException={4} response={5} token={6}
            let params: Array<ToString> = [getKey(), timeout, sent, completed, exception.isSome(), response, this]
            if (let Some(e) <- exception) {
                log.trace(CLASS_NAME, methodName, "400", params, e)
            } else {
                log.trace(CLASS_NAME, methodName, "400", params)
            }

            while (!this.completed) {
                if (this.exception.isNone()) {
                    try {
                        // @TRACE 408=key={0} wait max={1}
                        log.trace(CLASS_NAME, methodName, "408", [getKey(), timeout])

                        if (timeout.isNone()) {
                            responseLockCondition.wait()
                        } else {
                            responseLockCondition.wait(timeout: timeout())
                        }
                    } catch (e: Exception) {
                        exception = MqttException(e)
                    }
                }
                if (!this.completed) {
                    if (let Some(e) <- exception) {
                        // @TRACE 401=failed with exception
                        log.trace(CLASS_NAME, methodName, "401", None, e)
                        throw e
                    }

                    if (timeout.isSome()) {
                        // time up and still not completed
                        break
                    }
                }
            }
        }
        // @TRACE 402=key={0} response={1}
        log.trace(CLASS_NAME, methodName, "402", [getKey(), this.response])
        return this.response
    }

    /**
     * Mark the token as complete and ready for users to be notified.
     *
     * @param msg response message. Optional - there are no response messages for some flows
     * @param ex  if there was a problem store the exception in the token.
     */
    protected func markComplete(msg: ?MqttWireMessage, ex: ?MqttException): Unit {
        let methodName = "markComplete"
        // @TRACE 404=>key={0} response={1} excep={2}
        log.trace(CLASS_NAME, methodName, "404", [getKey(), msg, ex])

        synchronized(responseLock) {
            // ACK means that everything was OK, so mark the message for garbage collection.
            if (let Some(_: MqttAck) <- msg) {
                this.message = None
            }
            this.pendingComplete = true
            this.response = msg
            this.exception = ex
        }
    }

    /**
     * Notifies this token that a response message (an ACK or NACK) has been received.
     */
    protected func notifyComplete(): Unit {
        let methodName = "notifyComplete"
        // @TRACE 411=>key={0} response={1} excep={2}
        log.trace(CLASS_NAME, methodName, "404", [getKey(), this.response, this.exception])

        synchronized(responseLock) {
            // If pending complete is set then normally the token can be marked
            // as complete and users notified. An abnormal error may have
            // caused the client to shutdown beween pending complete being set and notifying the user. In this case - the action must be failed.
            if (exception.isNone() && pendingComplete) {
                completed = true
                pendingComplete = false
            } else {
                pendingComplete = false
            }

            responseLockCondition.notifyAll()
        }
        synchronized(tokenSentLock) {
            sent = true
            tokenSentLockCondition.notifyAll()
        }
    }

    /**
     * @throws MqttException
     */
    public func waitUntilSent(): Unit {
        let methodName = "waitUntilSent"
        synchronized(tokenSentLock) {
            synchronized(responseLock) {
                if (this.exception.isSome()) {
                    throw this.exception()
                }
            }
            while (!sent) {
                try {
                    // @TRACE 409=wait key={0}
                    log.trace(CLASS_NAME, methodName, "409", [getKey()])
                    tokenSentLockCondition.wait()
                } catch (e: Exception) {
                }
            }

            while (!sent) {
                if (this.exception.isNone()) {
                    throw ExceptionHelper.createMqttException(MqttException.REASON_CODE_UNEXPECTED_ERROR)
                }
                throw this.exception()
            }
        }
    }

    /**
     * Notifies this token that the associated message has been sent
     * (i.e. written to the TCP/IP socket).
     */
    protected func notifySent(): Unit {
        let methodName = "notifySent"
        // @TRACE 403=> key={0}
        log.trace(CLASS_NAME, methodName, "403", [getKey()])
        synchronized(responseLock) {
            this.response = None
            this.completed = false
        }
        synchronized(tokenSentLock) {
            sent = true
            tokenSentLockCondition.notifyAll()
        }
    }

    public func getClient(): ?IMqttAsyncClient {
        return client
    }

    protected func setClient(client: ?IMqttAsyncClient): Unit {
        this.client = client
    }

    /**
     * @throws MqttException
     */
    public func reset(): Unit {
        let methodName = "reset"
        if (isInUse()) {
            // Token is already in use - cannot reset
            throw MqttException(MqttException.REASON_CODE_TOKEN_INUSE)
        }
        // @TRACE 410=> key={0}
        log.trace(CLASS_NAME, methodName, "410", [getKey()])

        client = None
        completed = false
        response = None
        sent = false
        exception = None
        userContext = None
    }

    public func getMessage(): ?MqttMessage {
        return message
    }

    public func setMessage(msg: MqttMessage): Unit {
        this.message = msg
    }

    public func getWireMessage(): ?MqttWireMessage {
        return response
    }

    public func getTopics(): ?Array<String> {
        return topics
    }

    public func setTopics(topics: Array<String>): Unit {
        this.topics = topics.clone()
    }

    public func getUserContext(): ?Any {
        return userContext
    }

    public func setUserContext(userContext: ?Any): Unit {
        this.userContext = userContext
    }

    public func getKey(): ?String {
        return key
    }

    public func setKey(key: String): Unit {
        this.key = key
    }

    public func isNotified(): Bool {
        return notified
    }

    public func setNotified(notified: Bool): Unit {
        this.notified = notified
    }

    public func toString(): String {
        let tok: StringBuilder = StringBuilder()
        tok.append("key=${getKey()?.toString() ?? "None"}")
        tok.append(" ,topics=${getTopics()?.toString() ?? "None"}")
        let userContextStr = match (getUserContext()) {
            case Some(v: ToString) => v.toString()
            case Some(_) => "UserContext"
            case _ => "None"
        }
        tok.append(" ,usercontext=${userContextStr}")
        tok.append(" ,isComplete=${isComplete()}")
        tok.append(" ,isNotified=${isNotified()}")
        tok.append(" ,exception=${getException()?.toString() ?? "None"}")
        let str = match (getActionCallback()) {
            case None => "None"
            case _ => "ActionCallback"
        }
        tok.append(" ,actioncallback=${str}")

        return tok.toString()
    }

    public func getGrantedQos(): Array<Int64> {
        return if (let Some(v: MqttSuback) <- response) {
            v.getGrantedQos()
        } else {
            []
        }
    }

    public func getSessionPresent(): Bool {
        return if (let Some(v: MqttConnack) <- response) {
            v.getSessionPresent()
        } else {
            false
        }
    }

    public func getResponse(): ?MqttWireMessage {
        return response
    }
}
