/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights reserved.
 */
package mqtt4cj.mqttv3

public interface IMqttAsyncClient <: Resource {
    func connect(): IMqttToken

    func connect(options: MqttConnectOptions): IMqttToken

    func connect(userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func connect(options: MqttConnectOptions, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func disconnect(): IMqttToken

    func disconnect(quiesceTimeout: Duration): IMqttToken

    func disconnect(userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func disconnect(quiesceTimeout: Duration, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func disconnectForcibly(): Unit

    func disconnectForcibly(disconnectTimeout: Duration): Unit

    func disconnectForcibly(quiesceTimeout: Duration, disconnectTimeout: Duration): Unit

    func disconnectForcibly(quiesceTimeout: Duration, disconnectTimeout: Duration, sendDisconnectPacket: Bool): Unit

    func isConnected(): Bool

    func getClientId(): String

    func getServerURI(): String

    func publish(topic: String, payload: Array<Byte>, qos: Int64, retained: Bool): IMqttDeliveryToken

    func publish(
        topic: String,
        payload: Array<Byte>,
        qos: Int64,
        retained: Bool,
        userContext: ?Any,
        callback: ?IMqttActionListener
    ): IMqttDeliveryToken

    func publish(topic: String, message: MqttMessage): IMqttDeliveryToken

    func publish(topic: String, message: MqttMessage, userContext: ?Any, callback: ?IMqttActionListener): IMqttDeliveryToken

    func subscribe(topicFilter: String, qos: Int64): IMqttToken

    func subscribe(topicFilter: String, qos: Int64, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func subscribe(topicFilters: Array<String>, qos: Array<Int64>): IMqttToken

    func subscribe(topicFilters: Array<String>, qos: Array<Int64>, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func subscribe(
        topicFilter: String,
        qos: Int64,
        userContext: ?Any,
        callback: ?IMqttActionListener,
        messageListener: ?IMqttMessageListener
    ): IMqttToken

    func subscribe(topicFilter: String, qos: Int64, messageListener: ?IMqttMessageListener): IMqttToken

    func subscribe(topicFilters: Array<String>, qos: Array<Int64>, messageListeners: ?Array<?IMqttMessageListener>): IMqttToken

    func subscribe(
        topicFilters: Array<String>,
        qos: Array<Int64>,
        userContext: ?Any,
        callback: ?IMqttActionListener,
        messageListeners: ?Array<?IMqttMessageListener>
    ): IMqttToken

    func unsubscribe(topicFilter: String): IMqttToken

    func unsubscribe(topicFilters: Array<String>): IMqttToken

    func unsubscribe(topicFilter: String, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func unsubscribe(topicFilters: Array<String>, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

    func removeMessage(token: IMqttDeliveryToken): Bool

    func setCallback(callback: MqttCallback): Unit

    func getPendingDeliveryTokens(): Array<IMqttDeliveryToken>

    func setManualAcks(manualAcks: Bool): Unit

    func reconnect(): Unit

    func messageArrivedComplete(messageId: Int64, qos: Int64): Unit

    func setBufferOpts(bufferOpts: DisconnectedBufferOptions): Unit

    func getBufferedMessageCount(): Int64

    func getBufferedMessage(bufferIndex: Int64): MqttMessage

    func deleteBufferedMessage(bufferIndex: Int64): Unit

    func getInFlightMessageCount(): Int64

    func close(): Unit
}

/**
 * Lightweight client for talking to an MQTT server using non-blocking methods
 * that allow an operation to run in the background.
 *
 * This class <: the non-blocking IMqttAsyncClient client
 * interface allowing applications to initiate MQTT actions and then carry on
 * working while the MQTT action completes on a background thread. This
 * implementation is compatible with all Java SE runtimes from 1.7 and up.
 *
 * An application can connect to an MQTT server using:
 *   A plain TCP socket
 *   A secure SSL/TLS socket
 *
 * To enable messages to be delivered even across network and client restarts
 * messages need to be safely stored until the message has been delivered at the
 * requested quality of service. A pluggable persistence mechanism is provided
 * to store the messages.
 *
 * By default MqttDefaultFilePersistence is used to store messages to a
 * file. If persistence is set to None then messages are stored in memory and
 * hence can be lost if the client, Java runtime or device shuts down.
 *
 * If connecting with MqttConnectOptions#setCleanSession(Bool) set to
 * true it is safe to use memory persistence as all state is cleared when a
 * client disconnects. If connecting with cleanSession set to false in order to
 * provide reliable message delivery then a persistent message store such as the
 * default one should be used.
 *
 * The message store interface is pluggable. Different stores can be used by
 * implementing the MqttClientPersistence interface and passing it to
 * the clients constructor.
 *
 * @see IMqttAsyncClient
 */
public class MqttAsyncClient <: IMqttAsyncClient {
    static let CLASS_NAME = "MqttAsyncClient"
    let log: IMqttLogger = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, CLASS_NAME)

    private static let CLIENT_ID_PREFIX = "mqtt4cj"
    private static let QUIESCE_TIMEOUT = Duration.millisecond * 30000 // ms
    private static let DISCONNECT_TIMEOUT = Duration.millisecond * 10000 // ms
    static let clientLock = Mutex() // Simple lock
    static var reconnectDelay: Duration = Duration.second // Reconnect delay, starts at 1 second

    let clientId: String
    private let serverURI: String
    var comms: ClientComms
    private let highResolutionTimer: HighResolutionTimer
    private let topics: ConcurrentHashMap<String, MqttTopic>
    private let persistence: MqttClientPersistence
    private var mqttCallback: ?MqttCallback = None
    var connOpts: ?MqttConnectOptions = None
    private var userContext: ?Any = None
    var reconnectTimer: ?Timer = None // Automatic reconnect timer
    var reconnecting: Bool = false

    /**
     * Create an MqttAsyncClient that is used to communicate with an MQTT server.
     *
     * The address of a server can be specified on the constructor.
     * Alternatively a list containing one or more servers can be specified using the setServerURIs method on MqttConnectOptions.
     *
     * The serverURI parameter is typically used with the the clientId parameter to form a key.
     * The key is used to store and reference messages while they are being delivered.
     * Hence the serverURI specified on the constructor must still be specified even if a list of servers is specified on an MqttConnectOptions object.
     * The serverURI on the constructor must remain the same across restarts of the client
     * for delivery of messages to be maintained from a given client to a given server or set of servers.
     *
     * The address of the server to connect to is specified as a URI.
     * Two types of connection are supported tcp:// for a TCP connection and ssl:// for a TCP connection secured by SSL/TLS.
     * For example:
     *   tcp://localhost:1883
     *   ssl://localhost:8883
     * If the port is not specified, it will default to 1883 for tcp://" URIs, and 8883 for ssl:// URIs.
     *
     * A client identifier clientId must be specified and be less that 65535 Runeacters.
     * It must be unique across all clients connecting to the same server.
     * The clientId is used by the server to store data related to the client,
     * hence it is important that the clientId remain the same when connecting to a server
     * if durable subscriptions or reliable messaging are required.
     *
     * A convenience method is provided to generate a random client id that should satisfy this criteria - generateClientId().
     * As the client identifier is used by the server to identify a client when it reconnects,
     * the client must use the same identifier between connections if durable subscriptions or reliable delivery of messages is required.
     *
     * A persistence mechanism is used to enable reliable messaging.
     * For messages sent at qualities of service (QoS) 1 or 2 to be reliably delivered,
     * messages must be stored (on both the client and server) until the delivery of the message is complete.
     * If messages are not safely stored when being delivered then a failure in the client or server can result in lost messages.
     * A pluggable persistence mechanism is supported via the MqttClientPersistence interface.
     * An implementer of this interface that safely stores messages must be specified in order for delivery of messages to be reliable.
     * In addition MqttConnectOptions.setCleanSession(boolean) must be set to false.
     * In the event that only QoS 0 messages are sent or received or cleanSession is set to true then a safe store is not needed.
     *
     * An implementation of file-based persistence is provided in class MqttDefaultFilePersistence.
     * If no persistence is needed, the persistence parameter can be explicitly set to None.
     *
     * @param serverURI           the address of the server to connect to, specified as a URI. Can be overridden using MqttConnectOptions#setServerURIs(String[])
     * @param clientId            a client identifier that is unique on the server being connected to
     * @param persistence         the persistence class to use to store in-flight message. If null then the default persistence mechanism is used
     * @param pingSender          Custom MqttPingSender implementation.
     * @param executorService     used for managing threads. If null no executor service is used.
     * @param highResolutionTimer used for providing time values for keepalive ping scheduling. If {@code null}, a default timer is used
     * @throws IllegalArgumentException if the URI does not start with "tcp://", "ssl://" or "local://"
     * @throws IllegalArgumentException if the clientId is null or is greater than 65535 Runeacters in length
     * @throws MqttException            if any other problem was encountered
     */
    public static func build(
        serverURI: String,
        clientId: String,
        persistence!: ?MqttClientPersistence = MqttDefaultFilePersistence(),
        pingSender!: MqttPingSender = TimerPingSender(),
        highResolutionTimer!: HighResolutionTimer = SystemHighResolutionTimer()
    ): MqttAsyncClient {
        let client = MqttAsyncClient(serverURI, clientId, persistence, highResolutionTimer)
        client.persistence.open(clientId, serverURI)
        let comms = ClientComms.build(client, client.persistence, pingSender, client.highResolutionTimer)
        client.persistence.close()
        client.comms = comms
        return client
    }

    private init(
        serverURI: String,
        clientId: String,
        persistence: ?MqttClientPersistence,
        highResolutionTimer: ?HighResolutionTimer
    ) {
        let methodName: String = "MqttAsyncClient"

        log.setResourceName(clientId)

        // Count Runeacters, surrogate pairs count as one Runeacter.
        if (clientId.toRuneArray().size > 65535) {
            throw IllegalArgumentException("ClientId longer than 65535 Runeacters")
        }

        NetworkModuleService.validateURI(serverURI)

        this.serverURI = serverURI
        this.clientId = clientId

        this.persistence = persistence ?? MemoryPersistence() // none means ignore Persistence

        this.highResolutionTimer = highResolutionTimer ?? SystemHighResolutionTimer()

        // @TRACE 101=<init> ClientID={0} ServerURI={1} PersistenceType={2}
        log.trace(
            CLASS_NAME,
            methodName,
            "101",
            [clientId, serverURI, toString(this.persistence, objName: "MqttClientPersistence")]
        )

        this.comms = unsafe { zeroValue<ClientComms>() } // zeroValue, must be initialize in newMqttAsyncClient

        this.topics = ConcurrentHashMap<String, MqttTopic>()
    }

    /**
     * Factory method to create an array of network modules, one for each of the
     * supplied URIs
     *
     * @param address the URI for the server.
     * @param options the MqttConnectOptions for the connection.
     * @return a network module appropriate to the specified address.
     * @throws MqttException if an exception occurs creating the network Modules
     * @throws MqttSecurityException if an issue occurs creating an SSL / TLS Socket
     */
    protected func createNetworkModules(address: String, options: MqttConnectOptions): Array<NetworkModule> {
        let methodName: String = "createNetworkModules"
        // @TRACE 116=URI={0}
        log.trace(CLASS_NAME, methodName, "116", [address])

        let serverURIs: Array<String> = options.getServerURIs() ?? [address]
        let array: Array<String> = if (serverURIs.size == 0) {
            [address]
        } else {
            serverURIs
        }

        let networkModules: Array<NetworkModule> = Array<NetworkModule>(
            array.size,
            {i => createNetworkModule(array[i], options)}
        )

        log.trace(CLASS_NAME, methodName, "108")
        return networkModules
    }

    /**
     * Factory method to create the correct network module, based on the
     * supplied address URI.
     *
     * @param address the URI for the server.
     * @param options Connect options
     * @return a network module appropriate to the specified address.
     */
    private func createNetworkModule(address: String, options: MqttConnectOptions): NetworkModule {
        let methodName: String = "createNetworkModule"
        // @TRACE 115=URI={0}
        log.trace(CLASS_NAME, methodName, "115", [address])

        let netModule = NetworkModuleService.createInstance(address, options, clientId)

        return netModule
    }

    /**
     * Connects to an MQTT server using the default options.
     * <p>The default options are specified in {@link MqttConnectOptions} class.
     * </p>
     *
     * @param userContext optional object used to pass context to the callback. Use
     * null if not required.
     * @param callback optional listener that will be notified when the connect completes. Use
     * null if not required.
     * @throws MqttSecurityException  for security related problems
     * @throws MqttException  for non security related problems
     * @return token used to track and wait for the connect to complete. The token
     * will be passed to any callback that has been set.
     * @see #connect(MqttConnectOptions, Object, IMqttActionListener)
     */
    public func connect(userContext: ?Any, callback: ?IMqttActionListener): IMqttToken {
        return this.connect(MqttConnectOptions(), userContext, callback)
    }

    /*
     * Connect
     * @return IMqttToken - IMqttToken
     * @throws MqttSecurityException
     * @throws MqttException
     */
    public func connect(): IMqttToken {
        return this.connect(None, None)
    }

    /*
     * Connect
     * @param options - MqttConnectOptions
     * @return IMqttToken - IMqttToken
     * @throws MqttSecurityException
     * @throws MqttException
     */
    public func connect(options: MqttConnectOptions): IMqttToken {
        return this.connect(options, None, None)
    }

    /*
     * Connect
     * @param options - MqttConnectOptions
     * @param userContext - ?Any
     * @param callback - ?IMqttActionListener
     * @return IMqttToken - IMqttToken
     * @throws MqttSecurityException
     * @throws MqttException
     */
    public func connect(options: MqttConnectOptions, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken {
        let methodName: String = "connect"
        if (comms.isConnected()) {
            throw ExceptionHelper.createMqttException(MqttException.REASON_CODE_CLIENT_CONNECTED)
        }
        if (comms.isConnecting()) {
            throw MqttException(MqttException.REASON_CODE_CONNECT_IN_PROGRESS)
        }
        if (comms.isDisconnecting()) {
            throw MqttException(MqttException.REASON_CODE_CLIENT_DISCONNECTING)
        }
        if (comms.isClosed()) {
            throw MqttException(MqttException.REASON_CODE_CLIENT_CLOSED)
        }
        this.connOpts = options
        this.userContext = userContext
        let automaticReconnect: Bool = options.isAutomaticReconnect()

        // @TRACE 103=cleanSession={0} connectionTimeout={1} TimekeepAlive={2}
        // userName={3} password={4} will={5} userContext={6} callback={7}
        log.trace(
            CLASS_NAME,
            methodName,
            "103",
            [
                options.isCleanSession(),
                options.getConnectionTimeout(),
                options.getKeepAliveInterval(),
                options.getUserName(),
                toString(options.getPassword(), secure: true),
                options.getWillMessage(),
                toString(userContext, isNone: userContext.isNone()),
                toString(callback, isNone: callback.isNone(), objName: "IMqttActionListener")
            ]
        )
        comms.setNetworkModules(createNetworkModules(serverURI, options))
        comms.setReconnectCallback(MqttReconnectCallback(this, automaticReconnect))

        // Insert our own callback to iterate through the URIs till the connect succeeds
        let userToken: MqttToken = MqttToken(getClientId())
        let connectActionListener: ConnectActionListener = ConnectActionListener(
            this,
            persistence,
            comms,
            options,
            userToken,
            userContext,
            callback,
            reconnecting
        )
        userToken.setActionCallback(connectActionListener)
        userToken.setUserContext(this)

        // If we are using the MqttCallbackExtended, set it on the connectActionListener
        if (let Some(v: MqttCallbackExtended) <- this.mqttCallback) {
            connectActionListener.setMqttCallbackExtended(v)
        }

        comms.setNetworkModuleIndex(0)
        connectActionListener.connect()

        return userToken
    }

    /*
     * disconnect
     * @param userContext - ?Any
     * @param callback -  ?IMqttActionListener
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func disconnect(userContext: ?Any, callback: ?IMqttActionListener): IMqttToken {
        return this.disconnect(QUIESCE_TIMEOUT, userContext, callback)
    }

    /*
     * disconnect
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func disconnect(): IMqttToken {
        return this.disconnect(None, None)
    }

    /*
     * disconnect
     * @param quiesceTimeout - Duration
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func disconnect(quiesceTimeout: Duration): IMqttToken {
        return this.disconnect(quiesceTimeout, None, None)
    }

    /*
     * disconnect
     * @param quiesceTimeout - Duration
     * @param userContext - ?Any
     * @param callback - ?IMqttActionListener
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func disconnect(quiesceTimeout: Duration, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken {
        let methodName: String = "disconnect"
        // @TRACE 104=> quiesceTimeout={0} userContext={1} callback={2}
        log.trace(
            CLASS_NAME,
            methodName,
            "104",
            [
                quiesceTimeout,
                toString(userContext, isNone: userContext.isNone()),
                toString(callback, isNone: callback.isNone(), objName: "IMqttActionListener")
            ]
        )

        let token: MqttToken = MqttToken(getClientId())
        token.setActionCallback(callback)
        token.setUserContext(userContext)

        let disconnect: MqttDisconnect = MqttDisconnect()
        try {
            comms.disconnect(disconnect, quiesceTimeout, token)
        } catch (ex: MqttException) {
            // @TRACE 105=< exception
            log.trace(CLASS_NAME, methodName, "105", None, ex)
            throw ex
        }
        // @TRACE 108=<
        log.trace(CLASS_NAME, methodName, "108")

        return token
    }

    /*
     * disconnectForcibly
     * @throws MqttException
     */
    public func disconnectForcibly(): Unit {
        disconnectForcibly(QUIESCE_TIMEOUT, DISCONNECT_TIMEOUT)
    }

    /*
     * disconnectForcibly
     * @param disconnectTimeout - Duration
     * @throws MqttException
     */
    public func disconnectForcibly(disconnectTimeout: Duration): Unit {
        disconnectForcibly(QUIESCE_TIMEOUT, disconnectTimeout)
    }

    /*
     * disconnectForcibly
     * @param quiesceTimeout - Duration
     * @param disconnectTimeout - Duration
     * @throws MqttException
     */
    public func disconnectForcibly(quiesceTimeout: Duration, disconnectTimeout: Duration): Unit {
        comms.disconnectForcibly(quiesceTimeout, disconnectTimeout)
    }

    /*
     * disconnectForcibly
     * @param quiesceTimeout - Duration
     * @param disconnectTimeout - Duration
     * @param sendDisconnectPacket - Bool
     * @throws MqttException
     */
    public func disconnectForcibly(quiesceTimeout: Duration, disconnectTimeout: Duration, sendDisconnectPacket: Bool): Unit {
        comms.disconnectForcibly(quiesceTimeout, disconnectTimeout, sendDisconnectPacket)
    }

    /*
     * isConnected
     * @return Bool
     */
    public func isConnected(): Bool {
        return comms.isConnected()
    }

    /*
     * isConnecting
     * @return Bool
     */
    public func isConnecting(): Bool {
        return comms.isConnecting()
    }

    /*
     * getClientId
     * @return String
     */
    public func getClientId(): String {
        return clientId
    }

    /*
     * getServerURI
     * @return String
     */
    public func getServerURI(): String {
        return serverURI
    }

    /**
     * Returns the currently connected Server URI Implemented
     *
     * Where getServerURI only returns the URI that was provided in
     * MqttAsyncClient's constructor, getCurrentServerURI returns the URI of the
     * Server that the client is currently connected to. This would be different
     * in scenarios where multiple server URIs have been provided to the
     * MqttConnectOptions.
     *
     * @return the currently connected server URI
     */
    public func getCurrentServerURI(): String {
        return comms.getNetworkModules()[comms.getNetworkModuleIndex()].getServerURI()
    }

    protected func getTopic(topic: String): MqttTopic {
        MqttTopic.validate(topic, false /* wildcards NOT allowed */ )

        var result: ?MqttTopic = topics.get(topic)
        if (result.isNone()) {
            let v = MqttTopic(topic, comms)
            topics.add(topic, v)
            result = v
        }
        return result()
    }

    /*
     * Check and send a ping if needed.
     * By default, client sends PingReq to server to keep the connection to server.
     * For some platforms which cannot use this mechanism, such as Android,
     * developer needs to handle the ping request manually with this method.
     *
     * @throws for:MqttException other errors encountered while publishing the
     * message.
     */
    public func checkPing(_: ?Any, callback: IMqttActionListener): ?IMqttToken {
        let methodName: String = "ping"

        // @TRACE 117=>
        log.trace(CLASS_NAME, methodName, "117")

        let token: ?MqttToken = comms.checkForActivity(callback)
        // @TRACE 118=<
        log.trace(CLASS_NAME, methodName, "118")

        return try {
            token() as IMqttToken
        } catch (_) {
            None
        }
    }

    /*
     * subscribe
     * @param topicFilter - String
     * @param qos - Int64
     * @param userContext - ?Any
     * @param callback - ?IMqttActionListener
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribe(topicFilter: String, qos: Int64, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken {
        return this.subscribe([topicFilter], [qos], userContext, callback)
    }

    /*
     * subscribe
     * @param topicFilter - String
     * @param qos - Int64
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribe(topicFilter: String, qos: Int64): IMqttToken {
        return this.subscribe([topicFilter], [qos], None, None)
    }

    /*
     * subscribe
     * @param topicFilter - String
     * @param qos - Array<Int64>
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribe(topicFilters: Array<String>, qos: Array<Int64>): IMqttToken {
        return this.subscribe(topicFilters, qos, None, None)
    }

    /*
     * subscribe
     * @param topicFilter - String
     * @param qos - Array<Int64>
     * @param userContext - ?Any
     * @param callback - ?IMqttActionListener
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribe(
        topicFilters: Array<String>,
        qos: Array<Int64>,
        userContext: ?Any,
        callback: ?IMqttActionListener
    ): IMqttToken {
        if (topicFilters.size != qos.size) {
            throw IllegalArgumentException()
        }

        // remove any message handlers for individual topics and validate topicFilter
        for (topicFilter in topicFilters) {
            // Check if the topic filter is valid before subscribing
            MqttTopic.validate(topicFilter, true /* allow wildcards */ )
            this.comms.removeMessageListener(topicFilter)
        }

        return this.subscribeBase(topicFilters, qos, userContext, callback)
    }

    private func subscribeBase(
        topicFilters: Array<String>,
        qos: Array<Int64>,
        userContext: ?Any,
        callback: ?IMqttActionListener
    ): IMqttToken {
        let methodName: String = "subscribe"

        // Only Generate Log string if we are logging at FINE level
        if (log.isLoggable(IMqttLogger.TRACE)) {
            let subs = StringBuilder()
            for (i in 0..topicFilters.size) {
                if (i > 0) {
                    subs.append(", ")
                }
                subs.append("topic=${topicFilters[i]} qos=${qos[i]}")
            }
            // @TRACE 106=Subscribe topicFilter={0} userContext={1} callback={2}
            log.trace(
                CLASS_NAME,
                methodName,
                "106",
                [subs.toString(), toString(userContext, isNone: userContext.isNone()),
                    toString(callback, isNone: callback.isNone(), objName: "IMqttActionListener")]
            )
        }

        let token: MqttToken = MqttToken(getClientId())
        token.setActionCallback(callback)
        token.setUserContext(userContext)
        token.internalTok.setTopics(topicFilters)

        let register = MqttSubscribe(topicFilters, qos)

        comms.sendNoWait(register, token)
        // @TRACE 109=<
        log.trace(CLASS_NAME, methodName, "109")

        return token
    }

    /*
     * subscribe
     * @param topicFilter - String
     * @param qos - Int64
     * @param userContext - ?Any
     * @param callback - ?IMqttActionListener
     * @param messageListener - ?IMqttMessageListener
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribe(
        topicFilter: String,
        qos: Int64,
        userContext: ?Any,
        callback: ?IMqttActionListener,
        messageListener: ?IMqttMessageListener
    ): IMqttToken {
        return this.subscribe(
            [topicFilter],
            [qos],
            userContext,
            callback,
            [messageListener]
        )
    }

    /*
     * subscribe
     * @param topicFilter - String
     * @param qos - Int64
     * @param messageListener - ?IMqttMessageListener
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribe(topicFilter: String, qos: Int64, messageListener: ?IMqttMessageListener): IMqttToken {
        return this.subscribe(
            [topicFilter],
            [qos],
            None,
            None,
            [messageListener]
        )
    }

    /*
     * subscribe
     * @param topicFilter - Array<String>
     * @param qos - Array<Int64>
     * @param messageListener - ?Array<?IMqttMessageListener>
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribe(topicFilters: Array<String>, qos: Array<Int64>,
        messageListeners: ?Array<?IMqttMessageListener>): IMqttToken {
        return this.subscribe(topicFilters, qos, None, None, messageListeners)
    }

    /*
     * subscribe
     * @param topicFilter -  Array<String>
     * @param qos - Array<Int64>
     * @param userContext - ?Any
     * @param callback - ?IMqttActionListener
     * @param messageListeners - ?Array<?IMqttMessageListener>
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribe(
        topicFilters: Array<String>,
        qos: Array<Int64>,
        userContext: ?Any,
        callback: ?IMqttActionListener,
        messageListeners: ?Array<?IMqttMessageListener>
    ): IMqttToken {
        if ((messageListeners.isSome() && (messageListeners().size != qos.size)) || (qos.size != topicFilters.size)) {
            throw IllegalArgumentException()
        }

        // add or remove message handlers to the list for this client
        for (i in 0..topicFilters.size) {
            MqttTopic.validate(topicFilters[i], true) // allow wildcards
            if (messageListeners.isNone()) {
                this.comms.removeMessageListener(topicFilters[i])
            } else {
                this.comms.setMessageListener(topicFilters[i], messageListeners()[i]())
            }
        }

        let token: IMqttToken
        try {
            token = this.subscribeBase(topicFilters, qos, userContext, callback)
        } catch (e: Exception) {
            // if the subscribe fails, then we have to remove the message handlers
            for (topicFilter in topicFilters) {
                this.comms.removeMessageListener(topicFilter)
            }
            throw e
        }
        return token
    }

    /*
     * unsubscribe
     * @param topicFilter - String
     * @param userContext - ?Any
     * @param callback - ?IMqttActionListener
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func unsubscribe(topicFilter: String, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken {
        return unsubscribe([topicFilter], userContext, callback)
    }

    /*
     * unsubscribe
     * @param topicFilter - String
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func unsubscribe(topicFilter: String): IMqttToken {
        return unsubscribe([topicFilter], None, None)
    }

    /*
     * unsubscribe
     * @param topicFilters - Array<String>
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func unsubscribe(topicFilters: Array<String>): IMqttToken {
        return unsubscribe(topicFilters, None, None)
    }

    /*
     * unsubscribe
     * @param topicFilters - Array<String>
     * @param userContext - ?Any
     * @param callback - ?IMqttActionListener
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func unsubscribe(topicFilters: Array<String>, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken {
        let methodName: String = "unsubscribe"

        // Only Generate Log string if we are logging at FINE level
        if (log.isLoggable(IMqttLogger.TRACE)) {
            var subs: String = ""
            for (i in 0..topicFilters.size) {
                if (i > 0) {
                    subs += ", "
                }
                subs += topicFilters[i]
            }

            // @TRACE 107=Unsubscribe topic={0} userContext={1} callback={2}
            log.trace(
                CLASS_NAME,
                methodName,
                "107",
                [subs, toString(userContext, isNone: userContext.isNone()),
                    toString(callback, isNone: callback.isNone(), objName: "IMqttActionListener")]
            )
        }

        for (topicFilter in topicFilters) {
            // Check if the topic filter is valid before unsubscribing
            // Although we already checked when subscribing, but invalid
            // topic filter is meanless for unsubscribing, just prohibit it
            // to reduce unnecessary control packet send to broker.
            MqttTopic.validate(topicFilter, true) // allow wildcards
        }

        // remove message handlers from the list for this client
        for (topicFilter in topicFilters) {
            this.comms.removeMessageListener(topicFilter)
        }

        let token: MqttToken = MqttToken(getClientId())
        token.setActionCallback(callback)
        token.setUserContext(userContext)
        token.internalTok.setTopics(topicFilters)

        let unregister = MqttUnsubscribe(topicFilters)

        comms.sendNoWait(unregister, token)
        // @TRACE 110=<
        log.trace(CLASS_NAME, methodName, "110")

        return token
    }

    /*
     * removeMessage
     * @param token - IMqttDeliveryToken
     * @return Bool
     * @throws MqttException
     */
    public func removeMessage(token: IMqttDeliveryToken): Bool {
        return comms.removeMessage(token)
    }

    /*
     * setCallback
     * @param callback - MqttCallback
     */
    public func setCallback(callback: MqttCallback): Unit {
        this.mqttCallback = callback
        comms.setCallback(callback)
    }

    /*
     * setCallback
     * @param manualAcks - Bool
     */
    public func setManualAcks(manualAcks: Bool): Unit {
        comms.setManualAcks(manualAcks)
    }

    /*
     * messageArrivedComplete
     * @param messageId - Int64
     * @param qos - Int64
     * @throws MqttException
     */
    public func messageArrivedComplete(messageId: Int64, qos: Int64): Unit {
        comms.messageArrivedComplete(messageId, qos)
    }

    /**
     * Returns a randomly generated client identifier based on the the fixed
     * prefix (mqtt4cj) and the system time.
     *
     * When cleanSession is set to false, an application must ensure it uses the
     * same client identifier when it reconnects to the server to resume state
     * and maintain assured message delivery.
     *
     * @return a generated client identifier
     * @see MqttConnectOptions#setCleanSession(Bool)
     */
    public static func generateClientId(): String {
        // size of nanoTime = 15, so total size = 19 < 65535(defined in spec)
        return CLIENT_ID_PREFIX + DateTime.now().toUnixTimeStamp().toNanoseconds().format("x")
    }

    /*
     * getPendingDeliveryTokens
     * @return Array<IMqttDeliveryToken>
     */
    public func getPendingDeliveryTokens(): Array<IMqttDeliveryToken> {
        return comms.getPendingDeliveryTokens() |>
            map<MqttDeliveryToken, IMqttDeliveryToken> {v => (v as IMqttDeliveryToken)()} |> collectArray
    }

    /*
     * publish
     * @param topic - String
     * @param payload - Array<Byte>
     * @param qos - Int64
     * @param retained - Bool
     * @param userContext - ?Any
     * @param callback - ?IMqttActionListener
     * @return IMqttDeliveryToken - IMqttDeliveryToken
     * @throws MqttPersistenceException
     * @throws IllegalArgumentException
     * @throws MqttException
     */
    public func publish(
        topic: String,
        payload: Array<Byte>,
        qos: Int64,
        retained: Bool,
        userContext: ?Any,
        callback: ?IMqttActionListener
    ): IMqttDeliveryToken {
        let message: MqttMessage = MqttMessage(payload)
        message.setQos(qos)
        message.setRetained(retained)
        return this.publish(topic, message, userContext, callback)
    }

    /*
     * publish
     * @param topic - String
     * @param payload - Array<Byte>
     * @param qos - Int64
     * @param retained - Bool
     * @return IMqttDeliveryToken - IMqttDeliveryToken
     * @throws MqttPersistenceException
     * @throws IllegalArgumentException
     * @throws MqttException
     */
    public func publish(topic: String, payload: Array<Byte>, qos: Int64, retained: Bool): IMqttDeliveryToken {
        return this.publish(topic, payload, qos, retained, None, None)
    }

    /*
     * publish
     * @param topic - String
     * @param message - MqttMessage
     * @return IMqttDeliveryToken - IMqttDeliveryToken
     * @throws MqttPersistenceException
     * @throws IllegalArgumentException
     * @throws MqttException
     */
    public func publish(topic: String, message: MqttMessage): IMqttDeliveryToken {
        return this.publish(topic, message, None, None)
    }

    /*
     * publish
     * @param topic - String
     * @param message - MqttMessage
     * @param userContext - ?Any,
     * @param callback - ?IMqttActionListener
     * @return IMqttDeliveryToken - IMqttDeliveryToken
     * @throws MqttPersistenceException
     * @throws IllegalArgumentException
     * @throws MqttException
     */
    public func publish(topic: String, message: MqttMessage, userContext: ?Any, callback: ?IMqttActionListener): IMqttDeliveryToken {
        let methodName: String = "publish"
        // @TRACE 111=< topic={0} message={1}userContext={1} callback={2}
        log.trace(
            CLASS_NAME,
            methodName,
            "111",
            [topic, toString(userContext, isNone: userContext.isNone()),
                toString(callback, isNone: callback.isNone(), objName: "IMqttActionListener")]
        )

        // Checks if a topic is valid when publishing a message.
        MqttTopic.validate(topic, false /* wildcards NOT allowed */ )

        let token = MqttDeliveryToken(getClientId())
        token.setActionCallback(callback)
        token.setUserContext(userContext)
        token.setMessage(message)
        token.internalTok.setTopics([topic])

        let pubMsg = MqttPublish(topic, message)
        comms.sendNoWait(pubMsg, token)

        // @TRACE 112=<
        log.trace(CLASS_NAME, methodName, "112")

        return token
    }

    /**
     * User triggered attempt to reconnect
     *
     * @throws MqttException if there is an issue with reconnecting
     */
    public func reconnect(): Unit {
        let methodName: String = "reconnect"
        // @Trace 500=Attempting to reconnect client: {0}
        log.trace(CLASS_NAME, methodName, "500", [this.clientId])
        // Some checks to make sure that we're not attempting to reconnect an
        // already connected client
        if (comms.isConnected()) {
            throw ExceptionHelper.createMqttException(MqttException.REASON_CODE_CLIENT_CONNECTED)
        }
        if (comms.isConnecting()) {
            throw MqttException(MqttException.REASON_CODE_CONNECT_IN_PROGRESS)
        }
        if (comms.isDisconnecting()) {
            throw MqttException(MqttException.REASON_CODE_CLIENT_DISCONNECTING)
        }
        if (comms.isClosed()) {
            throw MqttException(MqttException.REASON_CODE_CLIENT_CLOSED)
        }
        // We don't want to spam the server
        stopReconnectCycle()

        attemptReconnect()
    }

    /**
     * Attempts to reconnect the client to the server. If successful it will
     * make sure that there are no further reconnects scheduled. However if the
     * connect fails, the delay will double up to 128 seconds and will
     * re-schedule the reconnect for after the delay.
     *
     * Any thrown exceptions are logged but not acted upon as it is assumed that
     * they are being thrown due to the server being offline and so reconnect
     * attempts will continue.
     */
    private func attemptReconnect(): Unit {
        let methodName: String = "attemptReconnect"
        // @Trace 500=Attempting to reconnect client: {0}
        log.trace(CLASS_NAME, methodName, "500", [this.clientId])
        try {
            connect(this.connOpts(), this.userContext, MqttReconnectActionListener(this, methodName))
        } catch (ex: MqttSecurityException) {
            // @TRACE 804=exception
            log.trace(CLASS_NAME, methodName, "804", None, ex)
        } catch (ex: MqttException) {
            // @TRACE 804=exception
            log.trace(CLASS_NAME, methodName, "804", None, ex)
        }
    }

    func startReconnectCycle(): Unit {
        let methodName: String = "startReconnectCycle"
        // @Trace 503=Start reconnect timer for client: {0}, delay: {1}
        log.trace(CLASS_NAME, methodName, "503", [this.clientId, reconnectDelay])
        reconnectTimer = Timer.once(reconnectDelay, reconnectTaskRun)
    }

    func stopReconnectCycle(): Unit {
        let methodName: String = "stopReconnectCycle"
        // @Trace 504=Stop reconnect timer for client: {0}
        log.trace(CLASS_NAME, methodName, "504", [this.clientId])
        synchronized(clientLock) {
            if (this.connOpts().isAutomaticReconnect()) {
                if (reconnectTimer.isSome()) {
                    reconnectTimer?.cancel()
                    reconnectTimer = None
                }
                reconnectDelay = Duration.second // Reset Delay Timer
            }
        }
    }

    /**
     * Sets the for:DisconnectedBufferOptions this client
     *
     * @param bufferOpts the DisconnectedBufferOptions
     */
    public func setBufferOpts(bufferOpts: DisconnectedBufferOptions): Unit {
        this.comms.setDisconnectedMessageBuffer(DisconnectedMessageBuffer(bufferOpts))
    }

    /**
     * Returns the number of messages in the Disconnected Message Buffer
     *
     * @return Count of messages in the buffer
     */
    public func getBufferedMessageCount(): Int64 {
        return this.comms.getBufferedMessageCount()
    }

    /**
     * Returns a message from the Disconnected Message Buffer
     *
     * @param bufferIndex the index of the message to be retrieved.
     * @return the message located at the bufferIndex
     */
    public func getBufferedMessage(bufferIndex: Int64): MqttMessage {
        return this.comms.getBufferedMessage(bufferIndex)
    }

    /**
     * Deletes a message from the Disconnected Message Buffer
     *
     * @param bufferIndex the index of the message to be deleted.
     */
    public func deleteBufferedMessage(bufferIndex: Int64): Unit {
        this.comms.deleteBufferedMessage(bufferIndex)
    }

    /**
     * Returns the current number of outgoing in-flight messages being sent by
     * the client. Note that this number cannot be guaranteed to be 100%
     * accurate as some messages may have been sent or queued in the time taken
     * for this method to return.
     *
     * @return the current number of in-flight messages.
     */
    public func getInFlightMessageCount(): Int64 {
        return this.comms.getActualInFlight()
    }

    /*
     * close
     */
    public func close(): Unit {
        close(false)
    }

    /*
     * close
     * @param force - Bool
     */
    public func close(force: Bool): Unit {
        let methodName: String = "close"
        // @TRACE 113=<
        log.trace(CLASS_NAME, methodName, "113")
        comms.close(force)
        // @TRACE 114=>
        log.trace(CLASS_NAME, methodName, "114")
    }

    /*
     * isClosed
     * @return Bool
     */
    public func isClosed(): Bool {
        comms.isClosed()
    }

    func reconnectTaskRun(): Unit {
        // @Trace 506=Triggering Automatic Reconnect attempt.
        log.trace(CLASS_NAME, "ReconnectTask.run", "506")
        attemptReconnect()
    }
}

class MqttReconnectCallback <: MqttCallbackExtended {
    let automaticReconnect: Bool
    let client: MqttAsyncClient

    init(client: MqttAsyncClient, isAutomaticReconnect: Bool) {
        this.automaticReconnect = isAutomaticReconnect
        this.client = client
    }

    public func connectionLost(_: Exception): Unit {
        if (automaticReconnect) {
            // Automatic reconnect is set so make sure comms is in resting state
            client.comms.setRestingState(true)
            client.reconnecting = true
            client.startReconnectCycle()
        }
    }

    public func messageArrived(_: String, _: MqttMessage): Unit {}

    public func deliveryComplete(_: IMqttDeliveryToken): Unit {}

    public func connectComplete(_: Bool, _: String): Unit {}
}

class MqttReconnectActionListener <: IMqttActionListener {
    let methodName: String
    let client: MqttAsyncClient

    init(client: MqttAsyncClient, methodName: String) {
        this.methodName = methodName
        this.client = client
    }

    public func onSuccess(asyncActionToken: IMqttToken): Unit {
        // @Trace 501=Automatic Reconnect Successful: {0}
        client.log.trace(MqttAsyncClient.CLASS_NAME, methodName, "501", [asyncActionToken.getClient()().getClientId()])
        client.comms.setRestingState(false)
        client.stopReconnectCycle()
    }

    public func onFailure(asyncActionToken: IMqttToken, _: Exception): Unit {
        // @Trace 502=Automatic Reconnect failed, rescheduling: {0}
        client.log.trace(MqttAsyncClient.CLASS_NAME, methodName, "502", [asyncActionToken.getClient()().getClientId()])
        if (MqttAsyncClient.reconnectDelay < client.connOpts().getMaxReconnectDelay()) {
            MqttAsyncClient.reconnectDelay = MqttAsyncClient.reconnectDelay * 2
        }
        rescheduleReconnectCycle(MqttAsyncClient.reconnectDelay)
    }

    private func rescheduleReconnectCycle(delay: Duration): Unit {
        let reschedulemethodName: String = methodName + ":rescheduleReconnectCycle"
        // @Trace 505=Rescheduling reconnect timer for client: {0}, delay: {1}
        client.log.trace(
            MqttAsyncClient.CLASS_NAME,
            reschedulemethodName,
            "505",
            [client.clientId, MqttAsyncClient.reconnectDelay]
        )
        synchronized(MqttAsyncClient.clientLock) {
            if (client.connOpts().isAutomaticReconnect()) {
                if (client.reconnectTimer.isSome()) {
                    client.reconnectTimer = Timer.once(delay, client.reconnectTaskRun)
                } else {
                    // The previous reconnect timer was cancelled
                    MqttAsyncClient.reconnectDelay = delay
                    client.startReconnectCycle()
                }
            }
        }
    }
}
