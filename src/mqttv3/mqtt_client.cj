/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

public interface IMqttClient <: Resource {
    func connect(): Unit
    func connect(options: MqttConnectOptions): Unit
    func connectWithResult(options: MqttConnectOptions): IMqttToken
    func disconnect(): Unit
    func disconnect(quiesceTimeout: Duration): Unit
    func disconnectForcibly(): Unit
    func disconnectForcibly(disconnectTimeout: Duration): Unit
    func disconnectForcibly(quiesceTimeout: Duration, disconnectTimeout: Duration): Unit
    func subscribe(topicFilter: String): Unit
    func subscribe(topicFilters: Array<String>): Unit
    func subscribe(topicFilter: String, qos: Int64): Unit
    func subscribe(topicFilters: Array<String>, qos: Array<Int64>): Unit
    func subscribe(topicFilter: String, messageListener: ?IMqttMessageListener): Unit
    func subscribe(topicFilters: Array<String>, messageListeners: ?Array<?IMqttMessageListener>): Unit
    func subscribe(topicFilter: String, qos: Int64, messageListener: ?IMqttMessageListener): Unit
    func subscribe(topicFilters: Array<String>, qos: Array<Int64>, messageListeners: ?Array<?IMqttMessageListener>): Unit
    func subscribeWithResponse(topicFilter: String): IMqttToken
    func subscribeWithResponse(topicFilter: String, messageListener: ?IMqttMessageListener): IMqttToken
    func subscribeWithResponse(topicFilter: String, qos: Int64): IMqttToken
    func subscribeWithResponse(topicFilter: String, qos: Int64, messageListener: ?IMqttMessageListener): IMqttToken
    func subscribeWithResponse(topicFilters: Array<String>): IMqttToken
    func subscribeWithResponse(topicFilters: Array<String>, messageListeners: Array<?IMqttMessageListener>): IMqttToken
    func subscribeWithResponse(topicFilters: Array<String>, qos: Array<Int64>): IMqttToken
    func subscribeWithResponse(
        topicFilters: Array<String>,
        qos: Array<Int64>,
        messageListeners: Array<?IMqttMessageListener>
    ): IMqttToken
    func unsubscribe(topicFilter: String): Unit
    func unsubscribe(topicFilters: Array<String>): Unit
    func publish(topic: String, payload: Array<Byte>, qos: Int64, retained: Bool): Unit
    func publish(topic: String, message: MqttMessage): Unit
    func setCallback(callback: MqttCallback): Unit
    func getTopic(topic: String): MqttTopic
    func isConnected(): Bool
    func getClientId(): String
    func getServerURI(): String
    func getPendingDeliveryTokens(): Array<IMqttDeliveryToken>
    func setManualAcks(manualAcks: Bool): Unit
    func reconnect(): Unit
    func messageArrivedComplete(messageId: Int64, qos: Int64): Unit
    func close(): Unit
}

/**
 * Lightweight client for talking to an MQTT server using methods that block until an operation completes.
 * This class implements the blocking IMqttClient client interface
 * where all actions block until they have completed (or timed out).
 *
 * An application can connect to an MQTT server using:
 *     A plain TCP socket
 *     An secure SSL/TLS socket
 *
 * To enable messages to be delivered even across network and client restarts
 * messages need to be safely stored until the message has been delivered at the requested quality of service.
 * A pluggable persistence mechanism is provided to store the messages.
 *
 * By default MqttDefaultFilePersistence is used to store messages to a file.
 * If persistence is set to None then messages are stored in memory
 * and hence can be lost if the client, process or device shuts down.
 *
 * If connecting with MqttConnectOptions.setCleanSession(boolean) set to true
 * it is safe to use memory persistence as all state it cleared when a client disconnects.
 * If connecting with cleanSession set to false,
 * to provide reliable message delivery then a persistent message store
 * should be used such as the default one.
 *
 * The message store interface is pluggable.
 * Different stores can be used by implementing the MqttClientPersistence interface
 * and passing it to the clients constructor.
 *
 * @see IMqttClient
 */
public class MqttClient <: IMqttClient {
    protected let aClient: MqttAsyncClient // Delegate implementation to MqttAsyncClient
    protected var timeToWait: ?Duration = None // How each:Int64 method should wait for action to complete

    public init(serverURI: String, clientId: String) {
        this(serverURI, clientId, MqttDefaultFilePersistence())
    }

    /**
     * Create an MqttClient that can be used to communicate with an MQTT server.
     *
     * The address of a server can be specified on the constructor.
     * Alternatively a list containing one or more servers can be specified using the setServerURIs method on MqttConnectOptions.
     * The serverURI parameter is typically used with the the clientId parameter to form a key.
     * The key is used to store and reference messages while they are being delivered.
     * Hence the serverURI specified on the constructor must still be specified
     * even if a list of servers is specified on an MqttConnectOptions object.
     * The serverURI on the constructor must remain the same across restarts of the client
     * for delivery of messages to be maintained from a given client to a given server or set of servers.
     *
     * The address of the server to connect to is specified as a URI.
     * Two types of connection are supported tcp:// for a TCP connection and ssl:// for a TCP connection secured by SSL/TLS.
     * For example:
     *     tcp://localhost:1883
     *     ssl://localhost:8883
     * If the port is not specified, it will default to 1883 for tcp://" URIs, and 8883 for ssl:// URIs.
     *
     * A client identifier clientId must be specified and be less that 65535 characters.
     * It must be unique across all clients connecting to the same server.
     * The clientId is used by the server to store data related to the client,
     * hence it is important that the clientId remain the same when connecting
     * to a server if durable subscriptions or reliable messaging are required.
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
     * @param serverURI   the address of the server to connect to, specified as a URI. Can be overridden using
     *                    {@link MqttConnectOptions#setServerURIs(Array<String>)}
     * @param clientId    a client identifier that is unique on the server being connected to
     * @param persistence the persistence class to use to store in-flight message. If None then the
     *                    default persistence mechanism is used
     * @throws IllegalArgumentException if the URI does not start with
     *                                  "tcp://", "ssl://" or "local://"
     * @throws IllegalArgumentException if the clientId is None or is greater than 65535 characters in size
     * @throws MqttException            if any other problem was encountered
     */
    public init(serverURI: String, clientId: String, persistence: ?MqttClientPersistence) {
        aClient = MqttAsyncClient.build(serverURI, clientId, persistence: persistence)
    }

    /**
     * Returns a randomly generated client identifier
     * based on the current user's login name and the system time.
     *
     * When cleanSession is set to false,
     * an application must ensure it uses the same client identifier
     * when it reconnects to the server to resume state and maintain
     * assured message delivery.
     *
     * @return a generated client identifier
     * @see MqttConnectOptions#setCleanSession(Bool)
     */
    public static func generateClientId(): String {
        return MqttAsyncClient.generateClientId()
    }

    /*
     * Connect
     * @throws MqttException
     */
    public func connect(): Unit {
        this.connect(MqttConnectOptions())
    }

    /*
     * Connect
     * @param options - MqttConnectOptions
     * @throws MqttSecurityException
     * @throws MqttException
     */
    public func connect(options: MqttConnectOptions): Unit {
        aClient.connect(options, None, None).waitForCompletion(getTimeToWait())
    }

    /*
     * connectWithResult
     * @param options - MqttConnectOptions
     * @return IMqttToken - IMqttToken
     * @throws MqttSecurityException
     * @throws MqttException
     */
    public func connectWithResult(options: MqttConnectOptions): IMqttToken {
        let tok: IMqttToken = aClient.connect(options, None, None)
        tok.waitForCompletion(getTimeToWait())
        return tok
    }

    /*
     * disconnect
     * @throws MqttException
     */
    public func disconnect(): Unit {
        aClient.disconnect().waitForCompletion()
    }

    /*
     * disconnect
     * @param quiesceTimeout - Duration
     * @throws MqttException
     */
    public func disconnect(quiesceTimeout: Duration): Unit {
        aClient.disconnect(quiesceTimeout, None, None).waitForCompletion()
    }

    /*
     * disconnectForcibly
     * @throws MqttException
     */
    public func disconnectForcibly(): Unit {
        aClient.disconnectForcibly()
    }

    /*
     * disconnectForcibly
     * @param disconnectTimeout - Duration
     * @throws MqttException
     */
    public func disconnectForcibly(disconnectTimeout: Duration): Unit {
        aClient.disconnectForcibly(disconnectTimeout)
    }

    /*
     * disconnectForcibly
     * @param quiesceTimeout - Duration
     * @param disconnectTimeout - Duration
     * @throws MqttException
     */
    public func disconnectForcibly(quiesceTimeout: Duration, disconnectTimeout: Duration): Unit {
        aClient.disconnectForcibly(quiesceTimeout, disconnectTimeout)
    }

    /**
     * Disconnects from the server forcibly to reset all the states. Could be useful when disconnect attempt failed.
     *
     * Because the client is able to establish the TCP/IP connection to a none MQTT server and it will certainly fail to
     * send the disconnect packet.
     *
     * @param quiesceTimeout       the amount of time in milliseconds to allow for existing work to finish before
     *                             disconnecting. A value of zero or less means the client will not quiesce.
     * @param disconnectTimeout    the amount of time in milliseconds to allow send disconnect packet to server.
     * @param sendDisconnectPacket if true, will send the disconnect packet to the server
     * @throws MqttException if any unexpected error
     */
    public func disconnectForcibly(quiesceTimeout: Duration, disconnectTimeout: Duration, sendDisconnectPacket: Bool): Unit {
        aClient.disconnectForcibly(quiesceTimeout, disconnectTimeout, sendDisconnectPacket)
    }

    /*
     * subscribe
     * @param topicFilter - String
     * @throws MqttException
     */
    public func subscribe(topicFilter: String): Unit {
        this.subscribe([topicFilter], [1])
    }

    /*
     * subscribe
     * @param topicFilters - Array<String>
     * @throws MqttException
     */
    public func subscribe(topicFilters: Array<String>): Unit {
        let qos = Array<Int64>(topicFilters.size, item: 1)
        this.subscribe(topicFilters, qos)
    }

    /*
     * subscribe
     * @param topicFilter - String
     * @param qos - Int64
     * @throws MqttException
     */
    public func subscribe(topicFilter: String, qos: Int64): Unit {
        this.subscribe([topicFilter], [qos])
    }

    /*
     * subscribe
     * @param topicFilters - Array<String>
     * @param qos - Array<Int64>
     * @throws MqttException
     */
    public func subscribe(topicFilters: Array<String>, qos: Array<Int64>): Unit {
        this.subscribe(topicFilters, qos, None)
    }

    /*
     * subscribe
     * @param topicFilter - String
     * @param messageListener - ?IMqttMessageListener
     * @throws MqttException
     */
    public func subscribe(topicFilter: String, messageListener: ?IMqttMessageListener): Unit {
        if (messageListener.isNone()) {
            this.subscribe([topicFilter], [1], None)
        }
        this.subscribe([topicFilter], [1], [messageListener])
    }

    /*
     * subscribe
     * @param topicFilters - Array<String>
     * @param messageListeners - ?Array<?IMqttMessageListener>
     * @throws MqttException
     */
    public func subscribe(topicFilters: Array<String>, messageListeners: ?Array<?IMqttMessageListener>): Unit {
        let qos = Array<Int64>(topicFilters.size, item: 1)
        this.subscribe(topicFilters, qos, messageListeners)
    }

    /*
     * subscribe
     * @param topicFilters - Array<String>
     * @param qos - Int64
     * @param messageListeners - ?IMqttMessageListener
     * @throws MqttException
     */
    public func subscribe(topicFilter: String, qos: Int64, messageListener: ?IMqttMessageListener): Unit {
        this.subscribe([topicFilter], [qos], [messageListener])
    }

    /*
     * subscribe
     * @param topicFilters - Array<String>
     * @param qos - Array<Int64>
     * @param messageListeners - ?Array<?IMqttMessageListener>
     * @throws MqttException
     */
    public func subscribe(topicFilters: Array<String>, qos: Array<Int64>,
        messageListeners: ?Array<?IMqttMessageListener>): Unit {
        let tok: IMqttToken = aClient.subscribe(topicFilters, qos, None, None, messageListeners)
        tok.waitForCompletion(getTimeToWait())
        let grantedQos: Array<Int64> = tok.getGrantedQos()
        qos[..grantedQos.size] = grantedQos[..]
        if (grantedQos.size == 1 && qos[0] == 0x80) {
            throw MqttException(MqttException.REASON_CODE_SUBSCRIBE_FAILED)
        }
    }

    /*
     * subscribeWithResponse
     * @param topicFilter - String
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribeWithResponse(topicFilter: String): IMqttToken {
        return this.subscribeWithResponse([topicFilter], [1])
    }

    /*
     * subscribeWithResponse
     * @param topicFilter - String
     * @param messageListener - ?IMqttMessageListener
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribeWithResponse(topicFilter: String, messageListener: ?IMqttMessageListener): IMqttToken {
        return this.subscribeWithResponse([topicFilter], [1], [messageListener])
    }

    /*
     * subscribeWithResponse
     * @param topicFilter - String
     * @param qos - Array<Int64>
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribeWithResponse(topicFilter: String, qos: Int64): IMqttToken {
        return this.subscribeWithResponse([topicFilter], [qos])
    }

    /*
     * subscribeWithResponse
     * @param topicFilter - String
     * @param qos - Array<Int64>
     * @param messageListener - ?IMqttMessageListener
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribeWithResponse(topicFilter: String, qos: Int64, messageListener: ?IMqttMessageListener): IMqttToken {
        return this.subscribeWithResponse([topicFilter], [qos], [messageListener])
    }

    /*
     * subscribeWithResponse
     * @param topicFilters - Array<String>
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribeWithResponse(topicFilters: Array<String>): IMqttToken {
        let qos = Array<Int64>(topicFilters.size, item: 1)
        return this.subscribeWithResponse(topicFilters, qos)
    }

    /*
     * subscribeWithResponse
     * @param topicFilters - Array<String>
     * @param messageListener - Array<?IMqttMessageListener>
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribeWithResponse(topicFilters: Array<String>, messageListeners: Array<?IMqttMessageListener>): IMqttToken {
        let qos = Array<Int64>(topicFilters.size, item: 1)
        return this.subscribeWithResponse(topicFilters, qos, messageListeners)
    }

    /*
     * subscribeWithResponse
     * @param topicFilters - Array<String>
     * @param qos - Array<Int64>
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribeWithResponse(topicFilters: Array<String>, qos: Array<Int64>): IMqttToken {
        return this.subscribeWithResponse(topicFilters, qos, None)
    }

    /*
     * subscribeWithResponse
     * @param topicFilters - Array<String>
     * @param qos - Array<Int64>
     * @param messageListener - Array<?IMqttMessageListener>
     * @return IMqttToken - IMqttToken
     * @throws MqttException
     */
    public func subscribeWithResponse(
        topicFilters: Array<String>,
        qos: Array<Int64>,
        messageListeners: Array<?IMqttMessageListener>
    ): IMqttToken {
        let tok: IMqttToken = aClient.subscribe(topicFilters, qos, None, None, messageListeners)
        tok.waitForCompletion(getTimeToWait())
        return tok
    }

    /*
     * unsubscribe
     * @param topicFilter - String
     * @throws MqttException
     */
    public func unsubscribe(topicFilter: String): Unit {
        unsubscribe([topicFilter])
    }

    /*
     * unsubscribe
     * @param topicFilters - Array<String>
     * @throws MqttException
     */
    public func unsubscribe(topicFilters: Array<String>): Unit {
        // message handlers removed in the async client unsubscribe below
        aClient.unsubscribe(topicFilters, None, None).waitForCompletion(getTimeToWait())
    }

    /*
     * publish
     * @param topic - String
     * @param payload - Array<Byte>
     * @param qos - Int64
     * @param retained - Bool
     * @throws MqttException
     */
    public func publish(topic: String, payload: Array<Byte>, qos: Int64, retained: Bool): Unit {
        let message: MqttMessage = MqttMessage(payload)
        message.setQos(qos)
        message.setRetained(retained)
        this.publish(topic, message)
    }

    /*
     * publish
     * @param topic - String
     * @param message - MqttMessage
     * @throws MqttException
     */
    public func publish(topic: String, message: MqttMessage): Unit {
        aClient.publish(topic, message, None, None).waitForCompletion(getTimeToWait())
    }

    /**
     * Return the maximum time to wait for an action to complete.
     *
     * @return the time to wait
     * @see MqttClient#setTimeToWait(Int64)
     */
    public func getTimeToWait(): ?Duration {
        return this.timeToWait
    }

    /**
     * Set the maximum time to wait for an action to complete.
     * Set the maximum time to wait for an action to complete before returning control to the invoking application.
     * Control is returned when:
     *     the action completes
     *     or when the timeout if exceeded
     *     or when the client is disconnect/shutdown
     * The default value is -1 which means the action will not timeout.
     * In the event of a timeout the action carries on running in the background until it completes.
     * The timeout is used on methods that block while the action is in progress.
     *
     * @param timeToWaitInMillis before the action times out. A value or 0 or -1 will wait until
     *                           the action finishes and not timeout.
     * @throws IllegalArgumentException if timeToWaitInMillis is invalid
     */
    public func setTimeToWait(timeToWaitInMillis: Duration): Unit {
        this.timeToWait = timeToWaitInMillis
    }

    /*
     * close
     */
    public func close(): Unit {
        aClient.close(false)
    }

    /*
     * close
     * @param force - Bool
     */
    public func close(force: Bool): Unit {
        aClient.close(force)
    }

    /*
     * isClosed
     * @return Bool
     */
    public func isClosed(): Bool {
        return aClient.isClosed()
    }

    /*
     * getClientId
     * @return String
     */
    public func getClientId(): String {
        return aClient.getClientId()
    }

    /*
     * getPendingDeliveryTokens
     * @return Array<IMqttDeliveryToken>
     */
    public func getPendingDeliveryTokens(): Array<IMqttDeliveryToken> {
        return aClient.getPendingDeliveryTokens()
    }

    /*
     * getServerURI
     * @return String
     */
    public func getServerURI(): String {
        return aClient.getServerURI()
    }

    /**
     * Returns the currently connected Server URI
     *
     * Where getServerURI only returns the URI that was provided in MqttAsyncClient's constructor,
     * getCurrentServerURI returns the URI of the Server that the client is currently connected to.
     * This would be different in scenarios where multiple server URIs have been provided to the MqttConnectOptions.
     *
     * @return the currently connected server URI
     */
    public func getCurrentServerURI(): String {
        return aClient.getCurrentServerURI()
    }

    /*
     * getServerURI
     * @param topic - String
     * @return MqttTopic
     */
    public func getTopic(topic: String): MqttTopic {
        return aClient.getTopic(topic)
    }

    /*
     * isConnected
     * @return Bool
     */
    public func isConnected(): Bool {
        return aClient.isConnected()
    }

    /*
     * isConnecting
     * @return Bool
     */
    public func isConnecting(): Bool {
        return aClient.isConnecting()
    }

    /*
     * setCallback
     * @param callback - MqttCallback
     */
    public func setCallback(callback: MqttCallback): Unit {
        aClient.setCallback(callback)
    }

    /*
     * setCallback
     * @param manualAcks - Bool
     */
    public func setManualAcks(manualAcks: Bool): Unit {
        aClient.setManualAcks(manualAcks)
    }

    /*
     * messageArrivedComplete
     * @param messageId - Int64
     * @param qos - Int64
     * @throws MqttException
     */
    public func messageArrivedComplete(messageId: Int64, qos: Int64): Unit {
        aClient.messageArrivedComplete(messageId, qos)
    }

    /**
     * Will attempt to reconnect to the server after the client has lost connection.
     *
     * @throws MqttException if an error occurs attempting to reconnect
     */
    public func reconnect(): Unit {
        aClient.reconnect()
    }
}
