/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights reserved.
 */
package mqtt4cj.mqttv3

/**
 * Handles client communications with the server. Sends and receives MQTT V3 messages.
 */
public class ClientComms {
    private static let CONNECTED: Byte = 0
    private static let CONNECTING: Byte = 1
    private static let DISCONNECTING: Byte = 2
    private static let DISCONNECTED: Byte = 3
    private static let CLOSED: Byte = 4
    let CLASS_NAME: String = "ClientComms"
    let log: IMqttLogger = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, CLASS_NAME)
    private let conLock: Monitor = Monitor() // Used to synchronize connection state
    private let client: IMqttAsyncClient
    private var stoppingComms: Bool = false
    private var conState: Byte = DISCONNECTED
    private var closePending: Bool = false
    private var resting: Bool = false
    var networkModuleIndex: Int64 = 0
    var _pingSender: ?MqttPingSender = None
    mut prop pingSender: MqttPingSender {
        get() {
            _pingSender()
        }
        set(v) {
            _pingSender = v
        }
    }
    var _persistence: ?MqttClientPersistence = None
    mut prop persistence: MqttClientPersistence {
        get() {
            _persistence()
        }
        set(v) {
            _persistence = v
        }
    }
    var _sender: ?CommsSender = None
    mut prop sender: CommsSender {
        get() {
            _sender()
        }
        set(v) {
            _sender = v
        }
    }
    var _receiver: ?CommsReceiver = None
    mut prop receiver: CommsReceiver {
        get() {
            _receiver()
        }
        set(v) {
            _receiver = v
        }
    }
    var _callback: ?CommsCallback = None
    mut prop callback: CommsCallback {
        get() {
            _callback()
        }
        set(v) {
            _callback = v
        }
    }
    var _clientState: ?ClientState = None
    mut prop clientState: ClientState {
        get() {
            _clientState()
        }
        set(v) {
            _clientState = v
        }
    }
    var _tokenStore: ?CommsTokenStore = None
    mut prop tokenStore: CommsTokenStore {
        get() {
            _tokenStore()
        }
        set(v) {
            _tokenStore = v
        }
    }
    var _conOptions: ?MqttConnectOptions = None
    mut prop conOptions: MqttConnectOptions {
        get() {
            _conOptions()
        }
        set(v) {
            _conOptions = v
        }
    }
    var _networkModules: ?Array<NetworkModule> = None
    mut prop networkModules: Array<NetworkModule> {
        get() {
            _networkModules()
        }
        set(v) {
            _networkModules = v
        }
    }
    var _disconnectedMessageBuffer: ?DisconnectedMessageBuffer = None
    mut prop disconnectedMessageBuffer: DisconnectedMessageBuffer {
        get() {
            _disconnectedMessageBuffer()
        }
        set(v) {
            _disconnectedMessageBuffer = v
        }
    }

    /**
     * Creates a new ClientComms object, using the specified module to handle the network calls.
     *
     * @param client              The IMqttAsyncClient
     * @param persistence         the MqttClientPersistence layer.
     * @param pingSender          the MqttPingSender
     * @param executorService     the ExecutorService
     * @param highResolutionTimer the HighResolutionTimer
     * @throws MqttException if an exception occurs whilst communicating with the server
     */
    private init(
        client: IMqttAsyncClient,
        persistence: MqttClientPersistence,
        pingSender: MqttPingSender
    ) {
        this.conState = DISCONNECTED
        this.client = client
        this.persistence = persistence
        this.pingSender = pingSender
    }

    /*
     * init
     * @param client
     * @param persistence
     * @param pingSender
     * @param highResolutionTimer
     * @return ClientComms
     * @throws MqttException
     */
    public static func build(
        client: IMqttAsyncClient,
        persistence: MqttClientPersistence,
        pingSender: MqttPingSender,
        highResolutionTimer: HighResolutionTimer
    ): ClientComms {
        let clientComms = ClientComms(client, persistence, pingSender)
        pingSender.initialize(clientComms)

        clientComms.tokenStore = CommsTokenStore(clientComms.getClient().getClientId())
        clientComms.callback = CommsCallback(clientComms)
        clientComms.clientState = ClientState(
            persistence,
            clientComms.tokenStore,
            clientComms.callback,
            clientComms,
            pingSender,
            highResolutionTimer
        )

        clientComms.callback.setClientState(clientComms.clientState)
        clientComms.log.setResourceName(clientComms.getClient().getClientId())
        return clientComms
    }

    /**
     * Sends a message to the server. Does not check if connected this validation must be done by invoking routines.
     *
     * @param message
     * @param token
     * @throws MqttException
     */
    func internalSend(message: MqttWireMessage, token: MqttToken): Unit {
        let methodName: String = "internalSend"
        // @TRACE 200=internalSend key={0} message={1} token={2}
        log.trace(CLASS_NAME, methodName, "200", [message.getKey(), message, token])

        if (token.getClient().isNone()) {
            // Associate the client with the token - also marks it as in use.
            token.internalTok.setClient(getClient())
        } else {
            // Token is already in use - cannot reuse
            // @TRACE 213=fail: token in use: key={0} message={1} token={2}
            log.trace(CLASS_NAME, methodName, "213", [message.getKey(), message, token])
            throw MqttException(MqttException.REASON_CODE_TOKEN_INUSE)
        }

        try {
            // Persist if needed and send the message
            this.clientState.send(message, token)
        } catch (e: MqttException) {
            token.internalTok.setClient(None) // undo client setting on error
            if (let Some(v) <- (message as MqttPublish)) {
                this.clientState.undo(v)
            }
            throw e
        }
    }

    /**
     * Sends a message to the broker if in connected state, but only waits for the message to be
     * stored, before returning.
     *
     * @param message The MqttWireMessage to send
     * @param token   The MqttToken to send.
     * @throws MqttException if an error occurs sending the message
     */
    public func sendNoWait(message: MqttWireMessage, token: MqttToken): Unit {
        let methodName: String = "sendNoWait"
        if (isConnected() || (!isConnected() && message is MqttConnect) || (isDisconnecting() &&
            message is MqttDisconnect)) {
            if (_disconnectedMessageBuffer.isSome() && disconnectedMessageBuffer.getMessageCount() != 0) {
                // @TRACE 507=Client Connected, Offline Buffer available, but not empty. Adding message to buffer. message={0}
                log.trace(CLASS_NAME, methodName, "507", [message.getKey()])
                if (disconnectedMessageBuffer.isPersistBuffer()) {
                    if (message is MqttPublish) {
                        this.clientState.persistBufferedMessage(message)
                    }
                }
                disconnectedMessageBuffer.putMessage(message, token)
            } else {
                this.internalSend(message, token)
            }
        } else if (_disconnectedMessageBuffer.isSome()) {
            // @TRACE 508=Offline Buffer available. Adding message to buffer. message={0}
            log.trace(CLASS_NAME, methodName, "508", [message.getKey()])
            if (disconnectedMessageBuffer.isPersistBuffer()) {
                this.clientState.persistBufferedMessage(message)
            }
            disconnectedMessageBuffer.putMessage(message, token)
        } else {
            // @TRACE 208=failed: not connected
            log.trace(CLASS_NAME, methodName, "208")
            throw ExceptionHelper.createMqttException(MqttException.REASON_CODE_CLIENT_NOT_CONNECTED)
        }
    }

    /**
     * Removes the message corresponding to the token from the outbound queue and persistence.
     *
     * @param token The IMqttDeliveryToken to remove
     * @return if the message is removed, then true, otherwise false
     * @throws MqttException if an error occurs sending the message
     */
    public func removeMessage(token: IMqttDeliveryToken): Bool {
        return this.clientState.removeMessage(token)
    }

    /**
     * Close and tidy up.
     *
     * Call each main class and let it tidy up e.g. releasing the token store which normally survives a disconnect.
     *
     * @param force - whether to force the connection to close.
     * @throws MqttException if not disconnected
     */
    public func close(force: Bool): Unit {
        let methodName: String = "close"
        synchronized(conLock) {
            if (!isClosed()) {
                // Must be disconnected before close can take place or if we are being forced
                if (!isDisconnected() || force) {
                    // @TRACE 224=failed: not disconnected
                    log.trace(CLASS_NAME, methodName, "224")

                    if (isConnecting()) {
                        throw MqttException(MqttException.REASON_CODE_CONNECT_IN_PROGRESS)
                    }
                    if (isConnected()) {
                        throw ExceptionHelper.createMqttException(MqttException.REASON_CODE_CLIENT_CONNECTED)
                    }
                    if (isDisconnecting()) {
                        closePending = true
                        return
                    }
                }

                conState = CLOSED
                // Don't shut down an externally supplied executor service 
                // shutdownExecutorService()
                // ShutdownConnection has already cleaned most things
                clientState.close()
                _clientState = None
                _callback = None
                _persistence = None
                _sender = None
                _pingSender = None
                _receiver = None
                _networkModules = None
                _conOptions = None
                _tokenStore = None
            }
        }
    }

    /**
     * Sends a connect message and waits for an ACK or NACK.
     * Connecting is a special case which will also start up the
     * network connection, receive thread, and keep alive thread.
     *
     * @param options The MqttConnectOptions for the connection
     * @param token   The MqttToken to track the connection
     * @throws MqttException if an error occurs when connecting
     */
    public func connect(options: MqttConnectOptions, token: MqttToken): Unit {
        let methodName: String = "connect"
        synchronized(conLock) {
            if (isDisconnected() && !closePending) {
                // @TRACE 214=state=CONNECTING
                log.trace(CLASS_NAME, methodName, "214")

                conState = CONNECTING

                conOptions = options

                let mqttconnect: MqttConnect = MqttConnect(
                    client.getClientId(),
                    options.getMqttVersion(),
                    options.isCleanSession(),
                    options.getKeepAliveInterval(),
                    options.getUserName(),
                    options.getPassword(),
                    options.getWillMessage(),
                    options.getWillDestination()
                )

                this.clientState.setKeepAlive(options.getKeepAliveInterval())
                this.clientState.setCleanSession(options.isCleanSession())
                this.clientState.setMaxInflight(options.getMaxInflight())

                tokenStore.open()
                let conbg: ConnectBG = ConnectBG(this, token, mqttconnect)
                conbg.start()
            } else {
                // @TRACE 207=connect failed: not disconnected {0}
                log.trace(CLASS_NAME, methodName, "207", [conState])
                if (isClosed() || closePending) {
                    throw MqttException(MqttException.REASON_CODE_CLIENT_CLOSED)
                } else if (isConnecting()) {
                    throw MqttException(MqttException.REASON_CODE_CONNECT_IN_PROGRESS)
                } else if (isDisconnecting()) {
                    throw MqttException(MqttException.REASON_CODE_CLIENT_DISCONNECTING)
                } else {
                    throw ExceptionHelper.createMqttException(MqttException.REASON_CODE_CLIENT_CONNECTED)
                }
            }
        }
    }

    /*
     * connect complete
     * @param cack
     * @param mex
     * @throws MqttException
     */
    public func connectComplete(cack: MqttConnack, mex: ?MqttException): Unit {
        let methodName: String = "connectComplete"
        let rc: Int64 = cack.getReturnCode()
        synchronized(conLock) {
            if (rc == 0) {
                // We've successfully connected
                // @TRACE 215=state=CONNECTED
                log.trace(CLASS_NAME, methodName, "215")

                conState = CONNECTED
                return
            }
        }

        // @TRACE 204=connect failed: rc={0}
        log.trace(CLASS_NAME, methodName, "204", [rc])
        throw mex()
    }

    /**
     * Shuts down the connection to the server. This may have been invoked as a result of a user calling disconnect or
     * an abnormal disconnection. The method may be invoked multiple times in parallel as each thread when it receives an error uses this method to ensure that shutdown completes successfully.
     *
     * @param token  the MqttToken To track closing the connection
     * @param reason the MqttException thrown requiring the connection to be shut down.
     */
    public func shutdownConnection(token: ?MqttToken, reason: ?MqttException): Unit {
        let methodName: String = "shutdownConnection"
        var wasConnected: Bool = false
        var endToken: ?MqttToken = None // Token to notify after disconnect completes

        // This method could concurrently be invoked from many places only allow it to run once.
        synchronized(conLock) {
            if (stoppingComms || closePending || isClosed()) {
                return
            }
            stoppingComms = true

            // @TRACE 216=state=DISCONNECTING
            log.trace(CLASS_NAME, methodName, "216")

            wasConnected = (isConnected() || isDisconnecting())
            conState = DISCONNECTING
        }

        // Update the token with the reason for shutdown if it is not already complete.
        if (let Some(v) <- token) {
            if (!v.isComplete()) {
                v.internalTok.setException(reason)
            }
        }

        // Stop the thread that is used to call the user back when actions complete
        callback.stop()

        // Stop the thread that handles inbound work from the network
        if (_receiver.isSome()) {
            receiver.stop()
        }

        // Stop the network module, send and receive now not possible
        try {
            if (let Some(arr) <- _networkModules) {
                let networkModule: NetworkModule = arr[networkModuleIndex]
                networkModule.stop()
            }
        } catch (ioe: Exception) {
            // Ignore as we are shutting down
        }

        // Stop any new tokens being saved by app and throwing an exception if they do
        tokenStore.quiesce(MqttException(MqttException.REASON_CODE_CLIENT_DISCONNECTING))

        // Notify any outstanding tokens with the exception of con or discon 
        // which may be returned and will be notified at the end
        endToken = handleOldTokens(token, reason)

        try {
            // Clean session handling and tidy up
            clientState.disconnected(reason)
            if (clientState.getCleanSession()) {
                callback.removeMessageListeners()
            }
        } catch (ex: Exception) {
            // Ignore as we are shutting down
        }

        if (_sender.isSome()) {
            sender.stop()
        }

        if (_pingSender.isSome()) {
            pingSender.stop()
        }

        try {
            if (_disconnectedMessageBuffer.isNone() && _persistence.isSome()) {
                persistence.close()
            }
        } catch (ex: Exception) {
            // Ignore as we are shutting down
        }
        // All disconnect logic has been completed allowing the client to be marked as disconnected.
        synchronized(conLock) {
            // @TRACE 217=state=DISCONNECTED
            log.trace(CLASS_NAME, methodName, "217")

            conState = DISCONNECTED
            stoppingComms = false
        }

        // Internal disconnect processing has completed.
        // If there is a disconnect token or a connect in error notify it now.
        // This is done at the end to allow a new connect to be processed 
        // and now throw a currently disconnecting error.
        // any outstanding tokens and unblock any waiters
        if (endToken.isSome() && _callback.isSome()) {
            callback.asyncOperationComplete(endToken())
        }

        if (wasConnected && _callback.isSome()) {
            callback.connectionLost(reason) // Let the user know client has disconnected either normally or abnormally
        }

        synchronized(conLock) {
            // While disconnecting, close may have been requested - try it now
            if (closePending) {
                try {
                    close(true)
                } catch (e: Exception) { // ignore any errors as closing
                }
            }
        }
    }

    // Tidy up. There may be tokens outstanding as the client was not disconnected/quiseced cleanly! 
    // Work out what tokens still need to be notified and waiters unblocked. 
    // Store the disconnect or connect token to notify after disconnect is complete.
    private func handleOldTokens(token: ?MqttToken, reason: ?MqttException): ?MqttToken {
        let methodName: String = "handleOldTokens"
        // @TRACE 222=>
        log.trace(CLASS_NAME, methodName, "222")

        var tokToNotifyLater: ?MqttToken = None
        try {
            // First the token that was related to the disconnect / shutdown may
            // not be in the token table - temporarily add it if not
            if (token.isSome()) {
                if (!token().isComplete() && tokenStore.getToken(token().internalTok.getKey()()).isNone()) {
                    tokenStore.saveToken(token(), token().internalTok.getKey()())
                }
            }

            let toksToNot: SyncList<MqttToken> = clientState.resolveOldTokens(reason)
            for (tok in toksToNot) {
                if (tok.internalTok.getKey() == MqttDisconnect.KEY || tok.internalTok.getKey() == MqttConnect.KEY) {
                    tokToNotifyLater = tok // Its con or discon so remember and notify @ end of disc routine
                } else {
                    // notify waiters and callbacks of outstanding tokens that a problem has occurred and disconnect is in progress
                    callback.asyncOperationComplete(tok)
                }
            }
        } catch (ex: Exception) {
            // Ignore as we are shutting down
        }
        return tokToNotifyLater
    }

    /*
     * close
     * @param disconnect
     * @param quiesceTimeout
     * @param token
     * @throws MqttException
     */
    public func disconnect(disconnect: MqttDisconnect, quiesceTimeout: Duration, token: MqttToken): Unit {
        let methodName: String = "disconnect"
        synchronized(conLock) {
            if (isClosed()) {
                // @TRACE 223=failed: in closed state
                log.trace(CLASS_NAME, methodName, "223")
                throw ExceptionHelper.createMqttException(MqttException.REASON_CODE_CLIENT_CLOSED)
            } else if (isDisconnected()) {
                // @TRACE 211=failed: already disconnected
                log.trace(CLASS_NAME, methodName, "211")
                throw ExceptionHelper.createMqttException(MqttException.REASON_CODE_CLIENT_ALREADY_DISCONNECTED)
            } else if (isDisconnecting()) {
                // @TRACE 219=failed: already disconnecting
                log.trace(CLASS_NAME, methodName, "219")
                throw ExceptionHelper.createMqttException(MqttException.REASON_CODE_CLIENT_DISCONNECTING)
            } else if (Thread.currentThread == callback.getThread()()) {
                // @TRACE 210=failed: called on callback thread
                log.trace(CLASS_NAME, methodName, "210")
                // Not allowed to call disconnect() from the callback, as it will deadlock.
                throw ExceptionHelper.createMqttException(MqttException.REASON_CODE_CLIENT_DISCONNECT_PROHIBITED)
            }

            // @TRACE 218=state=DISCONNECTING
            log.trace(CLASS_NAME, methodName, "218")
            conState = DISCONNECTING
            let discbg: DisconnectBG = DisconnectBG(this, disconnect, quiesceTimeout, token)
            discbg.start()
        }
    }

    /*
     * close force
     * @param quiesceTimeout
     * @param disconnectTimeout
     * @throws MqttException
     */
    public func disconnectForcibly(quiesceTimeout: Duration, disconnectTimeout: Duration): Unit {
        disconnectForcibly(quiesceTimeout, disconnectTimeout, true)
    }

    /**
     * Disconnect the connection and reset all the states.
     *
     * @param quiesceTimeout       How long to wait whilst quiesing before messages are deleted.
     * @param disconnectTimeout    How long to wait whilst disconnecting
     * @param sendDisconnectPacket If true, will send a disconnect packet
     * @throws MqttException if an error occurs whilst disconnecting
     */
    public func disconnectForcibly(quiesceTimeout: Duration, disconnectTimeout: Duration, sendDisconnectPacket: Bool): Unit {
        conState = DISCONNECTING
        // Allow current inbound and outbound work to complete
        if (_clientState.isSome()) {
            clientState.quiesce(quiesceTimeout)
        }
        let token: MqttToken = MqttToken(client.getClientId())
        try {
            // Send disconnect packet
            if (sendDisconnectPacket) {
                internalSend(MqttDisconnect(), token)

                // Wait util the disconnect packet sent with timeout
                token.waitForCompletion(disconnectTimeout)
            }
        } catch (ex: Exception) {
        // ignore, probably means we failed to send the disconnect packet.
        } finally {
            token.internalTok.markComplete(None, None)
            shutdownConnection(token, None)
        }
    }

    /*
     * isConnected
     * @return Bool
     */
    public func isConnected(): Bool {
        synchronized(conLock) {
            return conState == CONNECTED
        }
    }

    /*
     * isConnecting
     * @return Bool
     */
    public func isConnecting(): Bool {
        synchronized(conLock) {
            return conState == CONNECTING
        }
    }

    /*
     * isDisconnected
     * @return Bool
     */
    public func isDisconnected(): Bool {
        synchronized(conLock) {
            return conState == DISCONNECTED
        }
    }

    /*
     * isDisconnecting
     * @return Bool
     */
    public func isDisconnecting(): Bool {
        synchronized(conLock) {
            return conState == DISCONNECTING
        }
    }

    /*
     * isClosed
     * @return Bool
     */
    public func isClosed(): Bool {
        synchronized(conLock) {
            return conState == CLOSED
        }
    }

    /*
     * isResting
     * @return Bool
     */
    public func isResting(): Bool {
        synchronized(conLock) {
            return resting
        }
    }

    /*
     * setCallback
     * @param callback - MqttCallback
     */
    public func setCallback(mqttCallback: MqttCallback): Unit {
        this.callback.setCallback(mqttCallback)
    }

    /*
     * setReconnectCallback
     * @param callback - MqttCallbackExtended
     */
    public func setReconnectCallback(callback: MqttCallbackExtended): Unit {
        this.callback.setReconnectCallback(callback)
    }

    /*
     * setManualAcks
     * @param manualAcks - Bool
     */
    public func setManualAcks(manualAcks: Bool): Unit {
        this.callback.setManualAcks(manualAcks)
    }

    /*
     * messageArrivedComplete
     * @param messageId - id
     * @param qos - qos
     */
    public func messageArrivedComplete(messageId: Int64, qos: Int64): Unit {
        this.callback.messageArrivedComplete(messageId, qos)
    }

    /*
     * setMessageListener
     * @param topicFilter - String
     * @param messageListener - IMqttMessageListener
     */
    public func setMessageListener(topicFilter: String, messageListener: IMqttMessageListener): Unit {
        this.callback.setMessageListener(topicFilter, messageListener)
    }

    /*
     * removeMessageListener
     * @param topicFilter - String
     */
    public func removeMessageListener(topicFilter: String): Unit {
        this.callback.removeMessageListener(topicFilter)
    }

    protected func getTopic(topic: String): MqttTopic {
        return MqttTopic(topic, this)
    }

    /*
     * getNetworkModuleIndex
     * @return Int64 - ModuleIndex
     */
    public func getNetworkModuleIndex(): Int64 {
        return networkModuleIndex
    }

    /*
     * setNetworkModuleIndex
     * @param index - Int64
     */
    public func setNetworkModuleIndex(index: Int64): Unit {
        this.networkModuleIndex = index
    }

    /*
     * getNetworkModules
     * @return Array<NetworkModule> - Modules
     */
    public func getNetworkModules(): Array<NetworkModule> {
        return networkModules
    }

    /*
     * setNetworkModules
     * @param networkModules - Array<NetworkModule>
     */
    public func setNetworkModules(networkModules: Array<NetworkModule>): Unit {
        this.networkModules = networkModules.clone()
    }

    /*
     * getPendingDeliveryTokens
     * @return Array<NetworkModule>
     */
    public func getPendingDeliveryTokens(): Array<MqttDeliveryToken> {
        return tokenStore.getOutstandingDelTokens()
    }

    protected func deliveryComplete(msg: MqttPublish): Unit {
        this.clientState.deliveryComplete(msg)
    }

    protected func deliveryComplete(messageId: Int64): Unit {
        this.clientState.deliveryComplete(messageId)
    }

    /*
     * getClient
     * @return IMqttAsyncClient - IMqttAsyncClient
     */
    public func getClient(): IMqttAsyncClient {
        return client
    }

    /*
     * getKeepAlive
     * @return Duration
     */
    public func getKeepAlive(): Duration {
        return this.clientState.getKeepAlive()
    }

    /*
     * getConOptions
     * @return MqttConnectOptions
     */
    public func getConOptions(): MqttConnectOptions {
        return conOptions
    }

    /*
     * getDebug
     * @return HashMap<String, ToString>
     */
    public func getDebug(): HashMap<String, ToString> {
        let props: HashMap<String, ToString> = HashMap()
        props.add("conState", conState)
        props.add("serverURI", getClient().getServerURI())
        props.add("callback", toString(_callback, isNone: _callback.isNone(), objName: "CommsCallback"))
        props.add("stoppingComms", stoppingComms)
        return props
    }

    /*
     * Check and send a ping if needed and check for ping timeout.
     * Need to send a ping if nothing has been sent or received
     * in the last keepalive interval.
     */
    public func checkForActivity(): ?MqttToken {
        return this.checkForActivity(None)
    }

    /*
     * Check and send a ping if needed and check for ping timeout.
     * Need to send a ping if nothing has been sent or received
     * in the last keepalive interval.
     * Passes an IMqttActionListener to ClientState.checkForActivity
     * so that the callbacks are attached as soon as the token is created
     */
    public func checkForActivity(pingCallback: ?IMqttActionListener): ?MqttToken {
        var token: ?MqttToken = None
        try {
            token = clientState.checkForActivity(pingCallback)
        } catch (e: MqttException) {
            handleRunException(e)
        } catch (e: Exception) {
            handleRunException(e)
        }
        return token
    }

    private func handleRunException(ex: Exception): Unit {
        let methodName: String = "handleRunException"
        // @TRACE 804=exception
        log.trace(CLASS_NAME, methodName, "804", None, ex)
        let mex: MqttException = (ex as MqttException) ?? MqttException(MqttException.REASON_CODE_CONNECTION_LOST, ex)
        shutdownConnection(None, mex)
    }

    /**
     * When Automatic reconnect is enabled, we want ClientComs to enter the
     * 'resting' state if disconnected. This will allow us to publish messages
     *
     * @param resting if true, resting is enabled
     */
    public func setRestingState(resting: Bool): Unit {
        this.resting = resting
    }

    /*
     * setDisconnectedMessageBuffer
     * @param disconnectedMessageBuffer - DisconnectedMessageBuffer
     */
    public func setDisconnectedMessageBuffer(disconnectedMessageBuffer: DisconnectedMessageBuffer): Unit {
        this.disconnectedMessageBuffer = disconnectedMessageBuffer
    }

    /*
     * getBufferedMessageCount
     * @return Int64
     */
    public func getBufferedMessageCount(): Int64 {
        return this.disconnectedMessageBuffer.getMessageCount()
    }

    /*
     * getBufferedMessage
     * @param bufferIndex - id
     * @return MqttMessage - MqttMessage
     */
    public func getBufferedMessage(bufferIndex: Int64): MqttMessage {
        let send: ?MqttPublish = this.disconnectedMessageBuffer.getMessage(bufferIndex).getMessage() as MqttPublish
        return send().getMessage()
    }

    /*
     * deleteBufferedMessage
     * @param bufferIndex - id
     */
    public func deleteBufferedMessage(bufferIndex: Int64): Unit {
        this.disconnectedMessageBuffer.deleteMessage(bufferIndex)
    }

    /**
     * When the client connects, we want to send all messages from the
     * buffer first before allowing the user to send any messages
     */
    public func notifyConnect(): Unit {
        let methodName: String = "notifyConnect"
        if (_disconnectedMessageBuffer.isSome()) {
            // @TRACE 509=Client Connected, Offline Buffer Available. Sending Buffered Messages.
            log.trace(CLASS_NAME, methodName, "509", None)

            disconnectedMessageBuffer.setPublishCallback(ReconnectDisconnectedBufferCallback(this, methodName))
            disconnectedMessageBuffer.setMessageDiscardedCallBack(MessageDiscardedCallback(this))
            spawn {
                disconnectedMessageBuffer.run()
            }
        }
    }

    /*
     * getActualInFlight
     * @return Int64
     */
    public func getActualInFlight(): Int64 {
        return this.clientState.getActualInFlight()
    }
}

/**
 * Kick off the connect processing in the background so that it does not block. For instance the socket could take time to create.
 */
class ConnectBG {
    private let threadName: String
    let clientComms: ClientComms
    let conToken: MqttToken
    let conPacket: MqttConnect

    init(cc: ClientComms, cToken: MqttToken, cPacket: MqttConnect) {
        clientComms = cc
        conToken = cToken
        conPacket = cPacket
        threadName = "MQTT Con: " + clientComms.getClient().getClientId()
    }

    func start(): Unit {
        let furture = spawn {
            run()
        }
        furture.thread.name = threadName
    }

    public func run(): Unit {
        let methodName: String = "connectBG:run"
        var mqttEx: ?MqttException = None
        // @TRACE 220=>
        clientComms.log.trace(clientComms.CLASS_NAME, methodName, "220")

        try {
            // Reset an exception on existing delivery tokens.
            // This will have been set if disconnect occurred before delivery was
            // fully processed.
            let toks: Array<MqttDeliveryToken> = clientComms.tokenStore.getOutstandingDelTokens()
            for (tok in toks) {
                tok.internalTok.setException(None)
            }

            // Save the connect token in tokenStore as failure can occur before send
            clientComms.tokenStore.saveToken(conToken, conPacket)

            // Connect to the server at the network level e.g. TCP socket and then
            // start the background processing threads before sending the connect packet.
            let networkModule: NetworkModule = clientComms.networkModules[clientComms.networkModuleIndex]
            networkModule.start()
            let cid = clientComms.getClient().getClientId()
            clientComms.receiver = CommsReceiver(
                clientComms,
                clientComms.clientState,
                clientComms.tokenStore,
                networkModule.getInputStream()
            )
            clientComms.receiver.start("MQTT Rec: " + cid)
            clientComms.sender = CommsSender(
                clientComms,
                clientComms.clientState,
                clientComms.tokenStore,
                networkModule.getOutputStream()
            )
            clientComms.sender.start("MQTT Snd: " + cid)
            clientComms.callback.start("MQTT Call: " + cid)
            clientComms.internalSend(conPacket, conToken)
        } catch (ex: MqttException) {
            // @TRACE 212=connect failed: unexpected exception
            clientComms.log.trace(clientComms.CLASS_NAME, methodName, "212", None, ex)
            mqttEx = ex
        } catch (ex: Exception) {
            // @TRACE 209=connect failed: unexpected exception
            clientComms.log.trace(clientComms.CLASS_NAME, methodName, "209", None, ex)
            mqttEx = ExceptionHelper.createMqttException(ex)
        }

        if (mqttEx.isSome()) {
            clientComms.shutdownConnection(conToken, mqttEx)
        }
    }
}

/**
 * Kick off the disconnect processing in the background so that it does not block. For instance the quiesce
 */
class DisconnectBG {
    let clientComms: ClientComms
    let disconnect: MqttDisconnect
    let quiesceTimeout: Duration
    let token: MqttToken
    private var threadName: ?String = None

    init(clientComms: ClientComms, disconnect: MqttDisconnect, quiesceTimeout: Duration, token: MqttToken) {
        this.clientComms = clientComms
        this.disconnect = disconnect
        this.quiesceTimeout = quiesceTimeout
        this.token = token
    }

    func start(): Unit {
        threadName = "MQTT Disc: " + clientComms.getClient().getClientId()
        let furture = spawn {
            run()
        }
        furture.thread.name = threadName()
    }

    public func run(): Unit {
        let methodName: String = "disconnectBG:run"
        // @TRACE 221=>
        clientComms.log.trace(clientComms.CLASS_NAME, methodName, "221")

        // Allow current inbound and outbound work to complete
        clientComms.clientState.quiesce(quiesceTimeout)
        try {
            clientComms.internalSend(disconnect, token)
            // do not wait if the sender process is not running
            if (clientComms._sender.isSome() && clientComms.sender.isRunning()) {
                token.internalTok.waitUntilSent()
            }
        } catch (ex: MqttException) {
        } finally {
            token.internalTok.markComplete(None, None)
            if (clientComms._sender.isNone() || !clientComms.sender.isRunning()) {
                // if the sender process is not running 
                token.internalTok.notifyComplete()
            }
            clientComms.shutdownConnection(token, None)
        }
    }
}

class MessageDiscardedCallback <: IDiscardedBufferMessageCallback {
    let clientComms: ClientComms
    init(clientComms: ClientComms) {
        this.clientComms = clientComms
    }
    public func messageDiscarded(message: MqttWireMessage): Unit {
        if (clientComms.disconnectedMessageBuffer.isPersistBuffer()) {
            clientComms.clientState.unPersistBufferedMessage(message)
        }
    }
}

class ReconnectDisconnectedBufferCallback <: IDisconnectedBufferCallback {
    let methodName: String
    let clientComms: ClientComms
    init(clientComms: ClientComms, methodName: String) {
        this.methodName = methodName
        this.clientComms = clientComms
    }

    public func publishBufferedMessage(bufferedMessage: BufferedMessage): Unit {
        if (clientComms.isConnected()) {
            // First pass at making sure that we don't flood the in-flight messages
            while (clientComms.clientState.getActualInFlight() >= (clientComms.clientState.getMaxInFlight() - 3)) {
                // We need to Yield to the other threads to allow the in flight messages to clear
                // Thread.yield() // TODO
            }
            // @TRACE 510=Publishing Buffered message message={0}
            clientComms.log.trace(clientComms.CLASS_NAME, methodName, "510", [bufferedMessage.getMessage().getKey()])
            clientComms.internalSend(bufferedMessage.getMessage(), bufferedMessage.getToken())

            // Delete from persistence if in there
            clientComms.clientState.unPersistBufferedMessage(bufferedMessage.getMessage())
        } else {
            // @TRACE 208=failed: not connected
            clientComms.log.trace(clientComms.CLASS_NAME, methodName, "208")
            throw ExceptionHelper.createMqttException(MqttException.REASON_CODE_CLIENT_NOT_CONNECTED)
        }
    }
}
