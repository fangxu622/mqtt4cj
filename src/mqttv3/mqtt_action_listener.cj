/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

/**
 * Implementors of this interface will be notified when an asynchronous action completes.
 * A listener is registered on an MqttToken and a token is associated with an action like connect or publish.
 * When used with tokens on the MqttAsyncClient the listener will be called back on the MQTT client's thread.
 * The listener will be informed if the action succeeds or fails.
 * It is important that the listener returns control quickly otherwise the operation of the MQTT client will be stalled.
 */
public interface IMqttActionListener {
    /**
     * This method is invoked when an action has completed successfully.
     *
     * @param asyncActionToken associated with the action that has completed
     */
    func onSuccess(asyncActionToken: IMqttToken): Unit

    /**
     * This method is invoked when an action fails.
     * If a client is disconnected while an action is in progress onFailure will be called.
     * For connections that use cleanSession set to false, any QoS 1 and 2 messages that
     * are in the process of being delivered will be delivered to the requested
     * quality of service next time the client connects.
     *
     * @param asyncActionToken associated with the action that has failed
     * @param exception        thrown by the action that has failed
     */
    func onFailure(asyncActionToken: IMqttToken, exception: Exception): Unit
}

/**
 * This class handles the connection of the AsyncClient to one of the available URLs.
 * The URLs are supplied as either the singleton when the client is created, or as a list in the connect options.
 * This class uses its own onSuccess and onFailure callbacks in preference to the user supplied callbacks.
 * An attempt is made to connect to each URL in the list until either a connection attempt succeeds or all the URLs have been tried
 * If a connection succeeds then the users token is notified and the users onSuccess callback is called.
 * If a connection fails then another URL in the list is attempted, otherwise the users token is notified and the users onFailure callback is called
 */
public class ConnectActionListener <: IMqttActionListener {
    private let persistence: MqttClientPersistence
    //private let client: MqttAsyncClient
    private let comms: ClientComms
    private let options: MqttConnectOptions
    private let userToken: MqttToken
    private let userContext: ?Any
    private let originalMqttVersion: Int64
    private let reconnect: Bool
    private let userCallback: ?IMqttActionListener
    private var mqttCallbackExtended: ?MqttCallbackExtended = None

    /**
     * @param persistence  The MqttClientPersistence layer
     * @param client       the MqttAsyncClient
     * @param comms        ClientComms
     * @param options      the MqttConnectOptions
     * @param userToken    the MqttToken
     * @param userContext  the User Context Object
     * @param userCallback the IMqttActionListener as the callback for the user
     * @param reconnect    If true, this is a reconnect attempt
     */
    public init(
        //client: MqttAsyncClient,
        persistence: MqttClientPersistence,
        comms: ClientComms,
        options: MqttConnectOptions,
        userToken: MqttToken,
        userContext: ?Any,
        userCallback: ?IMqttActionListener,
        reconnect: Bool
    ) {
        this.persistence = persistence
        //this.client = client
        this.comms = comms
        this.options = options
        this.userToken = userToken
        this.userContext = userContext
        this.userCallback = userCallback
        this.originalMqttVersion = options.getMqttVersion()
        this.reconnect = reconnect
    }

    /**
     * If the connect succeeded then call the users onSuccess callback
     *
     * @param token the IMqttToken from the successful connection
     */
    public func onSuccess(token: IMqttToken): Unit {
        if (originalMqttVersion == MqttConnectOptions.MQTT_VERSION_DEFAULT) {
            options.setMqttVersion(MqttConnectOptions.MQTT_VERSION_DEFAULT)
        }
        userToken.internalTok.markComplete(token.getResponse()(), None)
        userToken.internalTok.notifyComplete()
        //userToken.internalTok.setClient(this.client)

        comms.notifyConnect()

        if (let Some(v) <- userCallback) {
            userToken.setUserContext(userContext)
            v.onSuccess(userToken)
        }

        if (let Some(v) <- mqttCallbackExtended) {
            let serverURI: String = comms.getNetworkModules()[comms.getNetworkModuleIndex()].getServerURI()
            v.connectComplete(reconnect, serverURI)
        }
    }

    /**
     * The connect failed, so try the next URI on the list.
     * If there are no more URIs, then fail the overall connect.
     *
     * @param token     the IMqttToken from the failed connection attempt
     * @param exception the Throwable exception from the failed connection attempt
     */
    public func onFailure(token: IMqttToken, exception: Exception): Unit {
        let numberOfURIs = comms.getNetworkModules().size
        let index = comms.getNetworkModuleIndex()

        if ((index + 1) < numberOfURIs || (originalMqttVersion == MqttConnectOptions.MQTT_VERSION_DEFAULT &&
            options.getMqttVersion() == MqttConnectOptions.MQTT_VERSION_3_1_1)) {
            if (originalMqttVersion == MqttConnectOptions.MQTT_VERSION_DEFAULT) {
                if (options.getMqttVersion() == MqttConnectOptions.MQTT_VERSION_3_1_1) {
                    options.setMqttVersion(MqttConnectOptions.MQTT_VERSION_3_1)
                } else {
                    options.setMqttVersion(MqttConnectOptions.MQTT_VERSION_3_1_1)
                    comms.setNetworkModuleIndex(index + 1)
                }
            } else {
                comms.setNetworkModuleIndex(index + 1)
            }
            try {
                connect()
            } catch (e: MqttPersistenceException) {
                onFailure(token, e) // try the next URI in the list
            }
        } else {
            if (originalMqttVersion == MqttConnectOptions.MQTT_VERSION_DEFAULT) {
                options.setMqttVersion(MqttConnectOptions.MQTT_VERSION_DEFAULT)
            }
            let ex: MqttException = (exception as MqttException).getOrDefault { => MqttException(exception)}
            userToken.internalTok.markComplete(None, ex)
            userToken.internalTok.notifyComplete()
            //userToken.internalTok.setClient(this.client)

            if (let Some(v) <- userCallback) {
                userToken.setUserContext(userContext)
                v.onFailure(userToken, exception)
            }
        }
    }

    /**
     * Start the connect processing
     *
     * @throws MqttPersistenceException if an error is thrown whilst setting up persistence
     */
    public func connect(): Unit {
        let token = MqttToken("client.getClientId()")
        token.setActionCallback(this)
        token.setUserContext(this)

        //persistence.open("client.getClientId()", client.getServerURI())

        if (options.isCleanSession()) {
            persistence.clear()
        }

        if (options.getMqttVersion() == MqttConnectOptions.MQTT_VERSION_DEFAULT) {
            options.setMqttVersion(MqttConnectOptions.MQTT_VERSION_3_1_1)
        }

        try {
            comms.connect(options, token)
        } catch (e: MqttException) {
            onFailure(token, e)
        }
    }

    /**
     * Set the MqttCallbackExtened callback to receive connectComplete callbacks
     *
     * @param mqttCallbackExtended the MqttCallbackExtended to be called when the connection completes
     */
    public func setMqttCallbackExtended(mqttCallbackExtended: MqttCallbackExtended): Unit {
        this.mqttCallbackExtended = mqttCallbackExtended
    }
}
