/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights reserved.
 */
package mqtt4cj.mqttv3

/**
 * Provides a mechanism for tracking the completion of an asynchronous task.
 *
 * When using the asynchronous/non-blocking MQTT programming interface all methods/operations
 *   that take any time (and in particular those that involve any network operation)
 *   return control to the caller immediately.
 * The operation then proceeds to run in the background so as not to block the invoking thread.
 * An IMqttToken is used to track the state of the operation.
 * An application can use the token to wait for an operation to complete.
 * A token is passed to callbacks once the operation completes and provides context linking it to the original request.
 * A token is associated with a single operation.
 *
 * An action is in progress until either:
 *   isComplete() returns true or
 *   getException() is not null.
 */
public interface IMqttToken <: ToString {

    /**
     * Blocks the current thread until the action this token is associated with has completed.
     *
     * @throws MqttException if there was a problem with the action associated with the token.
     * @see waitForCompletion(Int64)
     */
    func waitForCompletion(): Unit

    /**
     * Blocks the current thread until the action this token is associated with has completed.
     *
     * The timeout specifies the maximum time it will block for.
     * If the action completes before the timeout then control returns immediately,
     * if not it will block until the timeout expires.
     *
     * If the action being tracked fails or the timeout expires an exception will be thrown.
     * In the event of a timeout the action may complete after timeout.
     *
     * @param timeout the maximum amount of time to wait for, in milliseconds.
     * @throws MqttException if there was a problem with the action associated with the token.
     */
    func waitForCompletion(timeout: ?Duration): Unit

    /**
     * Returns whether or not the action has finished.
     *
     * True will be returned both in the case where the action finished successfully and in the case where it failed.
     * If the action failed getException() will be non null.
     *
     * @return whether or not the action has finished.
     */
    func isComplete(): Bool

    /**
     * Returns an exception providing more detail if an operation failed.
     *
     * While an action in in progress and when an action completes successfully null will be returned.
     * Certain errors like timeout or shutting down will not set the exception as the action has not failed or completed at that time
     *
     * @return exception may return an exception if the operation failed.
     *         Null will be returned while action is in progress and if action completes successfully.
     */
    func getException(): ?MqttException

    /**
     * Return the async listener for this token.
     *
     * @return listener that is set on the token or null if a listener is not registered.
     */
    func getActionCallback(): ?IMqttActionListener

    /**
     * Register a listener to be notified when an action completes.
     * Once a listener is registered it will be invoked when the action the token is associated with either succeeds or fails.
     *
     * @param listener to be invoked once the action completes
     */
    func setActionCallback(listener: ?IMqttActionListener): Unit

    /**
     * Returns the MQTT client that is responsible for processing the asynchronous action
     *
     * @return the client
     */
    func getClient(): ?IMqttAsyncClient

    /**
     * Returns the topic string(s) for the action being tracked by this token.
     * If the action has not been initiated or the action has not topic associated with it such as connect then null will be returned.
     *
     * @return the topic string(s) for the subscribe being tracked by this token or null
     */
    func getTopics(): ?Array<String>

    /**
     * Retrieve the context associated with an action.
     * Allows the ActionListener associated with an action to retrieve any context
     *   that was associated with the action when the action was invoked.
     * If not context was provided null is returned.
     *
     * @return Object context associated with an action or null if there is none.
     */
    func getUserContext(): ?Any

    /**
     * Store some context associated with an action.
     * Allows the caller of an action to store some context that can be accessed from within the ActionListener associated with the action.
     * This can be useful when the same ActionListener is associated with multiple actions
     *
     * @param userContext to associate with an action
     */
    func setUserContext(userContext: ?Any): Unit

    /**
     * Returns the message ID of the message that is associated with the token.
     * A message id of zero will be returned for tokens associated with connect,
     * disconnect and ping operations as there can only ever be one of these outstanding at a time.
     * For other operations the MQTT message id flowed over the network.
     *
     * @return the message ID of the message that is associated with the token
     */
    func getMessageId(): Int64

    /**
     * @return the granted QoS list from a suback
     */
    func getGrantedQos(): Array<Int64>

    /**
     * @return the session present flag from a connack
     */
    func getSessionPresent(): Bool

    /**
     * @return the response wire message
     */
    func getResponse(): ?MqttWireMessage
}

/**
 * Provides a mechanism for tracking the completion of an asynchronous action.
 * A token that implements the ImqttToken interface is returned from all non-blocking method with the exception of publish.
 *
 * @see IMqttToken
 */
public open class MqttToken <: IMqttToken {
    let monitor = Mutex()
    /**
     * A reference to the the class that provides most of the implementation of the MqttToken.
     * MQTT application programs must not use the internal class.
     */
    public let internalTok: Token

    /*
     * init
     * @param logContext - String
     */
    public init(logContext: String) {
        internalTok = Token(logContext)
    }

    /**
     * Returns an exception providing more detail if an operation failed.
     * <p>While an action in in progress and when an action completes successfully
     * null will be returned. Certain errors like timeout or shutting down will not
     * set the exception as the action has not failed or completed at that time
     * </p>
     * @return exception may return an exception if the operation failed. Null will be
     * returned while action is in progress and if action completes successfully.
     */
    public func getException(): ?MqttException {
        return internalTok.getException()
    }

    /**
     * Returns whether or not the action has finished.
     * <p>True will be returned both in the case where the action finished successfully
     * and in the case where it failed. If the action failed {@link #getException()} will
     * be non null.
     * </p>
     * @return whether or not the action has finished.
     */
    public func isComplete(): Bool {
        return internalTok.isComplete()
    }

    /**
     * Return the async listener for this token.
     * @return listener that is set on the token or null if a listener is not registered.
     */
    public func getActionCallback(): ?IMqttActionListener {
        return internalTok.getActionCallback()
    }

    /**
     * Register a listener to be notified when an action completes.
     * <p>Once a listener is registered it will be invoked when the action the token
     * is associated with either succeeds or fails.
     * </p>
     * @param listener to be invoked once the action completes
     */
    public func setActionCallback(listener: ?IMqttActionListener): Unit {
        internalTok.setActionCallback(listener)
    }

    /**
     * Blocks the current thread until the action this token is associated with has
     * completed.
     *
     * @throws MqttException if there was a problem with the action associated with the token.
     * @see #waitForCompletion(long)
     */
    public func waitForCompletion(): Unit {
        internalTok.waitForCompletion(None)
    }

    /**
     * Blocks the current thread until the action this token is associated with has
     * completed.
     * <p>The timeout specifies the maximum time it will block for. If the action
     * completes before the timeout then control returns immediately, if not
     * it will block until the timeout expires. </p>
     * <p>If the action being tracked fails or the timeout expires an exception will
     * be thrown. In the event of a timeout the action may complete after timeout.
     * </p>
     *
     * @param timeout the maximum amount of time to wait for, in milliseconds.
     * @throws MqttException if there was a problem with the action associated with the token.
     */
    public func waitForCompletion(timeout: ?Duration): Unit {
        internalTok.waitForCompletion(timeout)
    }

    /**
     * Returns the MQTT client that is responsible for processing the asynchronous
     * action
     * @return the client
     */
    public func getClient(): ?IMqttAsyncClient {
        return internalTok.getClient()
    }

    /**
     * Returns the topic string(s) for the action being tracked by this
     * token. If the action has not been initiated or the action has not
     * topic associated with it such as connect then null will be returned.
     *
     * @return the topic string(s) for the subscribe being tracked by this token or null
     */
    public func getTopics(): ?Array<String> {
        return internalTok.getTopics()
    }

    /**
     * Retrieve the context associated with an action.
     * <p>Allows the ActionListener associated with an action to retrieve any context
     * that was associated with the action when the action was invoked. If not
     * context was provided null is returned. </p>

     * @return Object context associated with an action or null if there is none.
     */
    public func getUserContext(): ?Any {
        return internalTok.getUserContext()
    }

    /**
     * Store some context associated with an action.
     * <p>Allows the caller of an action to store some context that can be
     * accessed from within the ActionListener associated with the action. This
     * can be useful when the same ActionListener is associated with multiple
     * actions</p>
     * @param userContext to associate with an action
     */
    public func setUserContext(userContext: ?Any): Unit {
        internalTok.setUserContext(userContext)
    }

    /**
     * Returns the message ID of the message that is associated with the token.
     * A message id of zero will be returned for tokens associated with
     * connect, disconnect and ping operations as there can only ever
     * be one of these outstanding at a time. For other operations
     * the MQTT message id flowed over the network.
     * @return the message ID of the message that is associated with the token
     */
    public func getMessageId(): Int64 {
        return internalTok.getMessageID()
    }

    /**
     * @return the granted QoS list from a suback
     */
    public func getGrantedQos(): Array<Int64> {
        return internalTok.getGrantedQos()
    }

    /**
     * @return the session present flag from a connack
     */
    public func getSessionPresent(): Bool {
        return internalTok.getSessionPresent()
    }

    /**
     * @return the response wire message
     */
    public func getResponse(): ?MqttWireMessage {
        return internalTok.getResponse()
    }

    /**
     * toString
     * @return String
     */
    public func toString(): String {
        return "MqttToken"
    }
}

/**
 * Provides a mechanism for tracking the delivery of a message.
 *
 * A subclass of IMqttToken that allows the delivery of a message to be tracked.
 * Unlike instances of IMqttToken delivery tokens can be used across connection and client restarts.
 * This enables the delivery of a messages to be tracked after failures.
 * There are two approaches
 *   A list of delivery tokens for in-flight messages can be obtained using IMqttAsyncClient.getPendingDeliveryTokens().
 *     The waitForCompletion method can then be used to block until the delivery is complete.
 *   A MqttCallback can be set on the client.
 *     Once a message has been delivered the MqttCallback.deliveryComplete(IMqttDeliveryToken) method
 *     will be called withe delivery token being passed as a parameter.
 * An action is in progress until either:
 *   isComplete() returns true or
 *   getException() is not null.
 *     If a client shuts down before delivery is complete an exception is returned.
 *     As long as the Java Runtime is not stopped a delivery token is valid across a connection disconnect and reconnect.
 *     In the event the client is shut down the getPendingDeliveryTokens method can be used
 *     once the client is restarted to obtain a list of delivery tokens for inflight messages.
 */
public interface IMqttDeliveryToken <: IMqttToken {
    /**
     * Returns the message associated with this token.
     * Until the message has been delivered, the message being delivered will be returned.
     * Once the message has been delivered null will be returned.
     *
     * @return the message associated with this token or null if already delivered.
     * @throws MqttException if there was a problem completing retrieving the message
     */
    func getMessage(): ?MqttMessage
}

/**
 * Provides a mechanism to track the delivery progress of a message.
 * Used to track the the delivery progress of a message
 * when a publish is executed in a non-blocking manner (run in the background)
 *
 * @see MqttToken
 */
public open class MqttDeliveryToken <: MqttToken & IMqttDeliveryToken {
    public init(logContext: String) {
        super(logContext)
    }

    /**
     * Returns the message associated with this token.
     * Until the message has been delivered, the message being delivered will be returned.
     * Once the message has been delivered null will be returned.
     *
     * @return the message associated with this token or null if already delivered.
     * @throws MqttException if there was a problem completing retrieving the message
     */
    public func getMessage(): ?MqttMessage {
        return internalTok.getMessage()
    }

    protected func setMessage(msg: MqttMessage): Unit {
        internalTok.setMessage(msg)
    }
}

public open class CommsTokenStore <: ToString {
    private static let CLASS_NAME: String = "CommsTokenStore"
    // Maps message-specific data (usually message IDs) to tokens
    private var tokens: ConcurrentHashMap<String, MqttToken>
    private let tokensLock: Mutex = Mutex()
    private let log: IMqttLogger = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, CLASS_NAME)
    private let logContext: String
    private var closedResponse: ?MqttException = None

    /*
     * init
     * @param logContext - String
     */
    public init(logContext: String) {
        let methodName: String = "<Init>"
        log.setResourceName(logContext)
        this.tokens = ConcurrentHashMap<String, MqttToken>()
        this.logContext = logContext
        // @TRACE 308=<>
        log.trace(CLASS_NAME, methodName, "308")
    }

    /**
     * Based on the message type that has just been received return the associated
     * token from the token store or None if one does not exist.
     *
     * @param message whose token is to be returned
     * @return token for the requested message
     */
    public func getToken(message: MqttWireMessage): ?MqttToken {
        let key: String = message.getKey()
        return tokens.get(key)
    }

    /**
     * Based on the message type that has just been received return the associated
     * token from the token store or None if one does not exist.
     *
     * @param key - String
     * @return token for the requested message
     */
    public func getToken(key: String): ?MqttToken {
        return tokens.get(key)
    }

    /**
     * removeToken
     *
     * @param message - ?MqttWireMessage
     * @return token tp remove
     */
    public func removeToken(message: ?MqttWireMessage): ?MqttToken {
        if (message.isSome()) {
            return removeToken(message().getKey())
        }
        return None
    }

    /**
     * removeToken
     *
     * @param key - ?String
     * @return token tp remove
     */
    public func removeToken(key: ?String): ?MqttToken {
        let methodName: String = "removeToken"
        // @TRACE 306=key={0}
        log.trace(CLASS_NAME, methodName, "306", [key])

        if (key.isSome()) {
            return tokens.remove(key())
        }
        return None
    }

    /**
     * Restores a token after a client restart.  This method could be called
     * for a SEND of CONFIRM, but either way, the original SEND is what's
     * needed to re-build the token.
     *
     * @param message The MqttPublish message to restore
     * @return MqttDeliveryToken
     */
    protected func restoreToken(message: MqttPublish): MqttDeliveryToken {
        let methodName: String = "restoreToken"
        let token: MqttDeliveryToken
        synchronized(tokensLock) {
            let key: String = message.getMessageId().toString()
            if (this.tokens.contains(key)) {
                token = (this.tokens[key] as MqttDeliveryToken)()
                // @TRACE 302=existing key={0} message={1} token={2}
                log.trace(CLASS_NAME, methodName, "302", [key, message, token])
            } else {
                token = MqttDeliveryToken(logContext)
                token.internalTok.setKey(key)
                this.tokens.add(key, token)
                // @TRACE 303=creating  token key={0} message={1} token={2}
                log.trace(CLASS_NAME, methodName, "303", [key, message, token])
            }
        }
        return token
    }

    // For outbound messages store the token in the token store
    // For pubrel use the existing publish token
    // throws MqttException
    protected func saveToken(token: MqttToken, message: MqttWireMessage): Unit {
        let methodName: String = "saveToken"

        synchronized(tokensLock) {
            if (closedResponse.isNone()) {
                let key: String = message.getKey()
                // @TRACE 300=key={0} message={1}
                log.trace(CLASS_NAME, methodName, "300", [key])
                saveToken(token, key)
            } else {
                throw closedResponse()
            }
        }
    }

    protected func saveToken(token: MqttToken, key: String): Unit {
        let methodName: String = "saveToken"
        synchronized(tokensLock) {
            // @TRACE 307=key={0} token={1}
            log.trace(CLASS_NAME, methodName, "307", [key, token.toString()])
            token.internalTok.setKey(key)
            this.tokens.add(key, token)
        }
    }

    protected func quiesce(quiesceResponse: MqttException): Unit {
        let methodName: String = "quiesce"
        synchronized(tokensLock) {
            // @TRACE 309=resp={0}
            log.trace(CLASS_NAME, methodName, "309", [quiesceResponse])

            closedResponse = quiesceResponse
        }
    }

    /*
     * open
     */
    public func open(): Unit {
        let methodName: String = "open"
        synchronized(tokensLock) {
            // @TRACE 310=>
            log.trace(CLASS_NAME, methodName, "310")

            closedResponse = None
        }
    }

    /*
     * getOutstandingDelTokens
     * @return Array<MqttDeliveryToken>
     */
    public func getOutstandingDelTokens(): Array<MqttDeliveryToken> {
        let methodName: String = "getOutstandingDelTokens"

        synchronized(tokensLock) {
            // @TRACE 311=>
            log.trace(CLASS_NAME, methodName, "311")

            let arr: Array<MqttDeliveryToken> = tokens |>
                filter<(String, MqttToken)> {
                tuple =>
                let token: MqttToken = tuple[1]
                if (token is MqttDeliveryToken) {
                    if (!token.internalTok.isNotified()) {
                        return true
                    }
                }
                return false
            } |> map<(String, MqttToken), MqttDeliveryToken> {tuple => (tuple[1] as MqttDeliveryToken)()} |> collectArray

            return arr
        }
    }

    /*
     * getOutstandingTokens
     * @return SyncList<MqttToken>
     */
    public func getOutstandingTokens(): SyncList<MqttToken> {
        let methodName: String = "getOutstandingTokens"
        synchronized(tokensLock) {
            // @TRACE 312=>
            log.trace(CLASS_NAME, methodName, "312")

            let list = SyncList<MqttToken>()
            for ((_, v) in tokens) {
                list.append(v)
            }
            return list
        }
    }

    /**
     * Empties the token store without notifying any of the tokens.
     */
    public func clear(): Unit {
        let methodName: String = "clear"
        // @TRACE 305=> {0} tokens
        log.trace(CLASS_NAME, methodName, "305", [tokens.size])
        synchronized(tokensLock) {
            tokens = ConcurrentHashMap<String, MqttToken>()
        }
    }

    /*
     * count
     * @return Int64
     */
    public func count(): Int64 {
        synchronized(tokensLock) {
            return tokens.size
        }
    }

    /*
     * toString
     * @return toString
     */
    public func toString(): String {
        let lineSep: String = "\n"
        let toks = StringBuilder()
        synchronized(tokensLock) {
            for ((_, v) in tokens) {
                toks.append("{${v.internalTok}}${lineSep}")
            }
            return toks.toString()
        }
    }
}
