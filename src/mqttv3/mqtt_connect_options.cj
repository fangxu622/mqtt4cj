/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

/**
 * Holds the set of options that control how the client connects to a server.
 */
public class MqttConnectOptions <: ToString {
    /**
     * The default keep alive interval in seconds if one is not specified
     */
    public static let KEEP_ALIVE_INTERVAL_DEFAULT: Int64 = 60
    /**
     * The default connection timeout in seconds if one is not specified
     */
    public static let CONNECTION_TIMEOUT_DEFAULT: Int64 = 30
    /**
     * The default max inflight if one is not specified
     */
    public static let MAX_INFLIGHT_DEFAULT: Int64 = 10
    /**
     * The default clean session setting if one is not specified
     */
    public static let CLEAN_SESSION_DEFAULT: Bool = true
    /**
     * The default MqttVersion is 3.1.1 first, dropping back to 3.1 if that fails
     */
    public static let MQTT_VERSION_DEFAULT: Int64 = 0
    /**
     * Mqtt Version 3.1
     */
    public static let MQTT_VERSION_3_1: Int64 = 3
    /**
     * Mqtt Version 3.1.1
     */
    public static let MQTT_VERSION_3_1_1: Int64 = 4

    private var maxInflight: Int64 = MAX_INFLIGHT_DEFAULT
    private var mqttVersion: Int64 = MQTT_VERSION_DEFAULT
    private var cleanSession: Bool = CLEAN_SESSION_DEFAULT
    private var connectionTimeout: Duration = Duration.second * CONNECTION_TIMEOUT_DEFAULT
    private var keepAliveInterval: Duration = Duration.second * KEEP_ALIVE_INTERVAL_DEFAULT
    private var automaticReconnect: Bool = false
    private var skipPortDuringHandshake: Bool = false
    private var httpsHostnameVerificationEnabled: Bool = true
    private var maxReconnectDelay: Duration = Duration.millisecond * 128000
    private var userName: ?String = None
    private var userpass: ?Array<Rune> = None
    private var willDestination: ?String = None
    private var willMessage: ?MqttMessage = None
    private var serverURIs: ?Array<String> = None
    private var socketFactory: ?SocketFactory = None
    private var tlsClientConfig: ?TlsClientConfig = None
    private var sslClientProps: ?HashMap<String, ToString> = None
    private var customWebSocketHeaders: ?HashMap<String, String> = None

    // Client Operation Parameters
    // private var executorServiceTimeout:Int64 = 1 // How long to wait in seconds when terminating the executor service.

    /**
     * Constructs a MqttConnectOptions object using the default values.
     * The defaults are:
     *   The keepalive interval is 60 seconds
     *   Clean Session is true
     *   The message delivery retry interval is 15 seconds
     *   The connection timeout period is 30 seconds
     *   No Will message is set
     *   A standard SocketFactory is used
     * More information about these values can be found in the setter methods.
     */
    public init() {
        // Initialise Base MqttConnectOptions Any
    }

    /**
     * Returns the userpass to use for the connection.
     *
     * @return the userpass to use for the connection.
     */
    public func getPassword(): ?Array<Rune> {
        return userpass
    }

    /**
     * Sets the userpass to use for the connection.
     *
     * @param userpass A Char Array of the userpass
     */
    public func setPassword(userpass: ?Array<Rune>): Unit {
        this.userpass = userpass?.clone()
    }

    /**
     * Returns the user name to use for the connection.
     *
     * @return the user name to use for the connection.
     */
    public func getUserName(): ?String {
        return userName
    }

    /**
     * Sets the user name to use for the connection.
     *
     * @param userName The Username as a String
     */
    public func setUserName(userName: ?String): Unit {
        this.userName = userName
    }

    /**
     * Get the maximum time (in millis) to wait between reconnects
     *
     * @return Get the maximum time (in millis) to wait between reconnects
     */
    public func getMaxReconnectDelay(): Duration {
        return maxReconnectDelay
    }

    /**
     * Set the maximum time to wait between reconnects
     *
     * @param maxReconnectDelay the duration (in millis)
     */
    public func setMaxReconnectDelay(maxReconnectDelay: Duration): Unit {
        this.maxReconnectDelay = maxReconnectDelay
    }

    /**
     * Sets the "Last Will and Testament" (LWT) for the connection. In the event
     * that this client unexpectedly loses its connection to the server, the server
     * will publish a message to itself using the supplied details.
     *
     * @param topic    the topic to publish to.
     * @param payload  the byte payload for the message.
     * @param qos      the quality of service to publish the message at (0, 1 or 2).
     * @param retained whether or not the message should be retained.
     */
    // public func setWill(topic: MqttTopic, payload: Array<Byte>, qos: Int64, retained: Bool): Unit {
    //     let topicS: String = topic.getName()
    //     validateWill(topicS, payload)
    //     this.setWill(topicS, MqttMessage(payload), qos, retained)
    // }

    /**
     * Sets the "Last Will and Testament" (LWT) for the connection. In the event
     * that this client unexpectedly loses its connection to the server, the server
     * will publish a message to itself using the supplied details.
     *
     * @param topic    the topic to publish to.
     * @param payload  the byte payload for the message.
     * @param qos      the quality of service to publish the message at (0, 1 or 2).
     * @param retained whether or not the message should be retained.
     */
    public func setWill(topic: String, payload: Array<Byte>, qos: Int64, retained: Bool): Unit {
        validateWill(topic, payload)
        this.setWill(topic, MqttMessage(payload), qos, retained)
    }

    /**
     * Validates the will fields.
     */
    private func validateWill(dest: String, _: Any): Unit {
        MqttTopic.validate(dest, false)
    }

    /**
     * Sets up the will information, based on the supplied parameters.
     *
     * @param topic    the topic to send the LWT message to
     * @param msg      the {@link MqttMessage} to send
     * @param qos      the QoS Level to send the message at
     * @param retained whether the message should be retained or not
     */
    protected func setWill(topic: String, msg: MqttMessage, qos: Int64, retained: Bool): Unit {
        willDestination = topic
        msg.setQos(qos)
        msg.setRetained(retained)
        // Prevent any more changes to the will message
        msg.setMutable(false)
        willMessage = msg
    }

    /**
     * Returns the "keep alive" interval.
     *
     * @return the keep alive interval.
     */
    public func getKeepAliveInterval(): Duration {
        return keepAliveInterval
    }

    /**
     * Sets the "keep alive" interval. This value, measured in seconds, defines the
     * maximum time interval between messages sent or received. It enables the
     * client to detect if the server is no longer available, without having to wait
     * for the TCP/IP timeout. The client will ensure that at least one message
     * travels across the network within each keep alive period. In the absence of a
     * data-related message during the time period, the client sends a very small
     * "ping" message, which the server will acknowledge. A value of 0 disables
     * keepalive processing in the client.
     *
     * The default value is 60 seconds
     *
     * @param keepAliveInterval the interval, measured in seconds, must be &gt= 0.
     * @throws IllegalArgumentException if the keepAliveInterval was invalid
     */
    public func setKeepAliveInterval(keepAliveInterval: Duration): Unit {
        this.keepAliveInterval = keepAliveInterval
    }

    /**
     * Returns the MQTT version.
     *
     * @return the MQTT version.
     * @see #setMqttVersion(Int64)
     */
    public func getMqttVersion(): Int64 {
        return mqttVersion
    }

    /**
     * Sets the MQTT version. The default action is to connect with version 3.1.1,
     * and to fall back to 3.1 if that fails. Version 3.1.1 or 3.1 can be selected
     * specifically, with no fall back, by using the MQTT_VERSION_3_1_1 or
     * MQTT_VERSION_3_1 options respectively.
     *
     * @param mqttVersion the version of the MQTT protocol.
     * @throws IllegalArgumentException If the MqttVersion supplied is invalid
     */
    public func setMqttVersion(mqttVersion: Int64): Unit {
        if (mqttVersion != MQTT_VERSION_DEFAULT && mqttVersion != MQTT_VERSION_3_1 && mqttVersion != MQTT_VERSION_3_1_1) {
            throw IllegalArgumentException(
                "An incorrect version was used \"${mqttVersion}\". Acceptable version options are ${MQTT_VERSION_DEFAULT}, ${MQTT_VERSION_3_1} and ${MQTT_VERSION_3_1_1}."
            )
        }
        this.mqttVersion = mqttVersion
    }

    /**
     * Returns the "max inflight". The max inflight limits to how many messages we
     * can send without receiving acknowledgments.
     *
     * @return the max inflight
     * @see #setMaxInflight(Int64)
     */
    public func getMaxInflight(): Int64 {
        return maxInflight
    }

    /**
     * Sets the "max inflight". please increase this value in a high traffic
     * environment.
     *
     * The default value is 10
     *
     * @param maxInflight the number of maxInfligt messages
     */
    public func setMaxInflight(maxInflight: Int64): Unit {
        if (maxInflight < 0) {
            throw IllegalArgumentException()
        }
        this.maxInflight = maxInflight
    }

    /**
     * Returns the connection timeout value.
     *
     * @return the connection timeout value.
     * @see #setConnectionTimeout(Int64)
     */
    public func getConnectionTimeout(): Duration {
        return connectionTimeout
    }

    /**
     * Sets the connection timeout value. This value, measured in seconds, defines
     * the maximum time interval the client will wait for the network connection to
     * the MQTT server to be established. The default timeout is 30 seconds. A value
     * of 0 disables timeout processing meaning the client will wait until the
     * network connection is made successfully or fails.
     *
     * @param connectionTimeout the timeout value, measured in seconds. It must be &gt0
     */
    public func setConnectionTimeout(connectionTimeout: Duration): Unit {
        this.connectionTimeout = connectionTimeout
    }

    /**
     * Returns the socket factory that will be used when connecting,
     * or None if one has not been set.
     *
     * @return The Socket Factory
     */
    public func getSocketFactory(): ?SocketFactory {
        return socketFactory
    }

    /**
     * Sets the SocketFactory to use. This allows an application to
     * apply its own policies around the creation of network sockets.
     *
     * @param socketFactory the factory to use.
     */
    public func setSocketFactory(socketFactory: ?SocketFactory): Unit {
        this.socketFactory = socketFactory
    }

    public func getTlsClientConfig(): ?TlsClientConfig {
        return tlsClientConfig
    }
    public func setTlsClientConfig(tlsClientConfig: ?TlsClientConfig): Unit {
        this.tlsClientConfig = tlsClientConfig
    }
    /**
     * Returns the topic to be used for last will and testament (LWT).
     *
     * @return the MqttTopic to use, or None if LWT is not set.
     * @see #setWill(MqttTopic, Array<Byte>, Int64, Bool)
     */
    public func getWillDestination(): ?String {
        return willDestination
    }

    /**
     * Returns the message to be sent as last will and testament (LWT). The returned
     * object is "read only". Calling any "setter" methods on the returned object
     * will result in an IllegalStateException being thrown.
     *
     * @return the message to use, or None if LWT is not set.
     */
    public func getWillMessage(): ?MqttMessage {
        return willMessage
    }

    /**
     * Returns whether the client and server should remember state for the client
     * across reconnects.
     *
     * @return the clean session flag
     */
    public func isCleanSession(): Bool {
        return this.cleanSession
    }

    /**
     * Sets whether the client and server should remember state across restarts and reconnects.
     *   If set to false both the client and server will maintain state across restarts of the client, the server and the connection. As state is maintained:
     *     Message delivery will be reliable meeting the specified QOS even if the client, server or connection are restarted.
     *     The server will treat a subscription as durable.
     *   If set to true the client and server will not maintain state across restarts of the client, the server or the connection. This means
     *     Message delivery to the specified QOS cannot be maintained if the client, server or connection are restarted
     *     The server will treat a subscription as non-durable
     *
     * @param cleanSession Set to True to enable cleanSession
     */
    public func setCleanSession(cleanSession: Bool): Unit {
        this.cleanSession = cleanSession
    }

    /**
     * Return a list of serverURIs the client may connect to
     *
     * @return the serverURIs or None if not set
     */
    public func getServerURIs(): ?Array<String> {
        return serverURIs
    }

    /**
     * Set a list of one or more serverURIs the client may connect to.
     * Each serverURI specifies the address of a server that the client may connect to.
     * Two types of connection are supported tcp:// for a TCP connection and ssl:// for a TCP connection secured by SSL/TLS.
     * For example:
     *   tcp://localhost:1883
     *   ssl://localhost:8883
     * If the port is not specified, it will default to 1883 for tcp://" URIs, and 8883 for ssl:// URIs.
     * If serverURIs is set then it overrides the serverURI parameter passed in on the constructor of the MQTT client.
     * When an attempt to connect is initiated the client will start with the first serverURI in the list
     * and work through the list until a connection is established with a server.
     * If a connection cannot be made to any of the servers then the connect attempt fails.
     * Specifying a list of servers that a client may connect to has several uses:
     *   High Availability and reliable message delivery
     *     Some MQTT servers support a high availability feature where two or more "equal" MQTT servers share state.
     *     An MQTT client can connect to any of the "equal" servers and be assured that messages are reliably delivered
     *     and durable subscriptions are maintained no matter which server the client connects to.
     *     The cleansession flag must be set to false if durable subscriptions and/or reliable message delivery is required.
     *   Hunt List
     *     A set of servers may be specified that are not "equal" (as in the high availability option).
     *     As no state is shared across the servers reliable message delivery and durable subscriptions are not valid.
     *     The cleansession flag must be set to true if the hunt list mode is used
     *
     * @param serverURIs to be used by the client
     */
    public func setServerURIs(serverURIs: Array<String>): Unit {
        for (serverURI in serverURIs) {
            NetworkModuleService.validateURI(serverURI)
        }
        this.serverURIs = serverURIs.clone()
    }

    /**
     * Returns whether the client will automatically attempt to reconnect to the
     * server if the connection is lost
     *
     * @return the automatic reconnection flag.
     */
    public func isAutomaticReconnect(): Bool {
        return automaticReconnect
    }

    /**
     * Sets whether the client will automatically attempt to reconnect to the server if the connection is lost.
     *   If set to false, the client will not attempt to automatically reconnect to the server in the event that the connection is lost.
     *   If set to true, in the event that the connection is lost, the client will attempt to reconnect to the server.
     *     It will initially wait 1 second before it attempts to reconnect,
     *     for every failed reconnect attempt, the delay will double
     *     until it is at 2 minutes at which point the delay will stay at 2 minutes.
     *
     * @param automaticReconnect If set to True, Automatic Reconnect will be enabled
     */
    public func setAutomaticReconnect(automaticReconnect: Bool): Unit {
        this.automaticReconnect = automaticReconnect
    }

    /**
     * Returns whether to skip a port during a handshake
     *
     * @return skipPortDuringHandshake
     */
    public func isSkipPortDuringHandshake(): Bool {
        return skipPortDuringHandshake
    }

    /**
     * Sets a flag that indicates whether to add a port to the host during a handshake
     *
     * @param skip if set to True, the port will not be added
     */
    public func setSkipPortDuringHandshake(skip: Bool): Unit {
        this.skipPortDuringHandshake = skip
    }

    /**
     * @return The Debug HashMap<String,ToString>
     */
    public func getDebug(): HashMap<String, ToString> {
        let strNull: String = "None"
        let p: HashMap<String, ToString> = HashMap<String, ToString>()
        p.put("MqttVersion", getMqttVersion())
        p.put("CleanSession", isCleanSession())
        p.put("ConTimeout", getConnectionTimeout())
        p.put("KeepAliveInterval", getKeepAliveInterval())
        p.put("UserName", getUserName() ?? strNull)
        p.put("WillDestination", getWillDestination() ?? strNull)
        if (getSocketFactory().isNone()) {
            p.put("SocketFactory", strNull)
        } else {
            p.put("SocketFactory", "SocketFactory")
        }
        if (getTlsClientConfig().isNone()) {
            p.put("TlsClientConfig", strNull)
        } else {
            p.put("TlsClientConfig", "TlsClientConfig")
        }
        p.put("SkipPortDuringHandshake", isSkipPortDuringHandshake())
        return p
    }

    public func getCustomWebSocketHeaders(): ?HashMap<String, String> {
        return customWebSocketHeaders
    }

    /**
     * Sets the Custom WebSocket Headers for the WebSocket Connection.
     *
     * @param props The custom WebSocket headers
     */
    public func setCustomWebSocketHeaders(props: ?HashMap<String, String>): Unit {
        this.customWebSocketHeaders = props
    }

    public func toString(): String {
        return "Connection options"
    }
}
