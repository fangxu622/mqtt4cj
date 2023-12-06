/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

/**
 * Thrown if an error occurs communicating with the server.
 */
public open class MqttException <: Exception {
    private static let serialVersionUID: Int64 = 300

    /**
     * Client encountered an exception.  Use the #getCause()
     * method to get the underlying reason.
     */
    public static let REASON_CODE_CLIENT_EXCEPTION: Int64 = 0x00

    // CONNACK return codes
    /** The protocol version requested is not supported by the server. */
    public static let REASON_CODE_INVALID_PROTOCOL_VERSION: Int64 = 0x01

    /** The server has rejected the supplied client ID */
    public static let REASON_CODE_INVALID_CLIENT_ID: Int64 = 0x02

    /** The broker was not available to handle the request. */
    public static let REASON_CODE_BROKER_UNAVAILABLE: Int64 = 0x03

    /** Authentication with the server has failed, due to a bad user name or password. */
    public static let REASON_CODE_FAILED_AUTHENTICATION: Int64 = 0x04

    /** Not authorized to perform the requested operation */
    public static let REASON_CODE_NOT_AUTHORIZED: Int64 = 0x05

    /** An unexpected error has occurred. */
    public static let REASON_CODE_UNEXPECTED_ERROR: Int64 = 0x06

    /** Error from subscribe - returned from the server. */
    public static let REASON_CODE_SUBSCRIBE_FAILED: Int64 = 0x80

    /**
     * Client timed out while waiting for a response from the server.
     * The server is no longer responding to keep-alive messages.
     */
    public static let REASON_CODE_CLIENT_TIMEOUT: Int64 = 32000

    /**
     * Internal error, caused by no new message IDs being available.
     */
    public static let REASON_CODE_NO_MESSAGE_IDS_AVAILABLE: Int64 = 32001

    /**
     * Client timed out while waiting to write messages to the server.
     */
    public static let REASON_CODE_WRITE_TIMEOUT: Int64 = 32002

    /**
     * The client is already connected.
     */
    public static let REASON_CODE_CLIENT_CONNECTED: Int64 = 32100

    /**
     * The client is already disconnected.
     */
    public static let REASON_CODE_CLIENT_ALREADY_DISCONNECTED: Int64 = 32101

    /**
     * The client is currently disconnecting and cannot accept any new work.
     * This can occur when waiting on a token, and then disconnecting the client.
     * If the message delivery does not complete within the quiesce timeout
     * period, then the waiting token will be notified with an exception.
     */
    public static let REASON_CODE_CLIENT_DISCONNECTING: Int64 = 32102

    /** Unable to connect to server */
    public static let REASON_CODE_SERVER_CONNECT_ERROR: Int64 = 32103

    /**
     * The client is not connected to the server.  The MqttClient#connect()
     * or MqttClient#connect(MqttConnectOptions) method must be called
     * first.  It is also possible that the connection was lost - see
     * MqttClient#setCallback(MqttCallback) for a way to track lost
     * connections.
     */
    public static let REASON_CODE_CLIENT_NOT_CONNECTED: Int64 = 32104

    /**
     * Server URI and supplied SocketFactory do not match.
     * URIs beginning tcp:// must use a SocketFactory,
     * and URIs beginning ssl:// must use a SSLSocketFactory.
     */
    public static let REASON_CODE_SOCKET_FACTORY_MISMATCH: Int64 = 32105

    /**
     * SSL configuration error.
     */
    public static let REASON_CODE_SSL_CONFIG_ERROR: Int64 = 32106

    /**
     * Thrown when an attempt to call MqttClient#disconnect() has been
     * made from within a method on MqttCallback.  These methods are invoked
     * by the client's thread, and must not be used to control disconnection.
     *
     * @see MqttCallback#messageArrived(String, MqttMessage)
     */
    public static let REASON_CODE_CLIENT_DISCONNECT_PROHIBITED: Int64 = 32107

    /**
     * Protocol error: the message was not recognized as a valid MQTT packet.
     * Possible reasons for this include connecting to a non-MQTT server, or
     * connecting to an SSL server port when the client isn't using SSL.
     */
    public static let REASON_CODE_INVALID_MESSAGE: Int64 = 32108

    /**
     * The client has been unexpectedly disconnected from the server. The #getCause() cause
     * will provide more details.
     */
    public static let REASON_CODE_CONNECTION_LOST: Int64 = 32109

    /**
     * A connect operation in already in progress, only one connect can happen
     * at a time.
     */
    public static let REASON_CODE_CONNECT_IN_PROGRESS: Int64 = 32110

    /**
     * The client is closed - no operations are permitted on the client in this
     * state.  New up a new client to continue.
     */
    public static let REASON_CODE_CLIENT_CLOSED: Int64 = 32111

    /**
     * A request has been made to use a token that is already associated with
     * another action.  If the action is complete the reset() can be called on the
     * token to allow it to be reused.
     */
    public static let REASON_CODE_TOKEN_INUSE: Int64 = 32201

    /**
     * A request has been made to send a message but the maximum number of inflight
     * messages has already been reached. Once one or more messages have been moved
     * then new messages can be sent.
     */
    public static let REASON_CODE_MAX_INFLIGHT: Int64 = 32202

    /**
     * The Client has attempted to publish a message whilst in the 'resting' / offline
     * state with Disconnected Publishing enabled, however the buffer is full and
     * deleteOldestMessages is disabled, therefore no more messages can be published
     * until the client reconnects, or the application deletes buffered message
     * manually.
     */
    public static let REASON_CODE_DISCONNECTED_BUFFER_FULL: Int64 = 32203

    private var reasonCode: Int64 = 0
    private var cause: ?Exception = None

    /**
     * Constructs a new MqttException with the specified code
     * as the underlying reason.
     * @param reasonCode the reason code for the exception.
     */
    public init(reasonCode: Int64) {
        this.reasonCode = reasonCode
    }

    /**
     * Constructs a new MqttException with the specified
     * Throwable as the underlying reason.
     * @param cause the underlying cause of the exception.
     */
    public init(cause: Exception) {
        this.reasonCode = REASON_CODE_CLIENT_EXCEPTION
        this.cause = cause
    }

    /**
     * Constructs a new MqttException with the specified
     * Throwable as the underlying reason.
     * @param reason the reason code for the exception.
     * @param cause the underlying cause of the exception.
     */
    public init(reason: Int64, cause: Exception) {
        this.reasonCode = reason
        this.cause = cause
    }

    /**
     * Returns the reason code for this exception.
     * @return the code representing the reason for this exception.
     */
    public func getReasonCode(): Int64 {
        return reasonCode
    }

    /**
     * Returns the underlying cause of this exception, if available.
     * @return the that:Exception was the root cause of this exception,
     * which may be null.
     */
    public func getCause(): ?Exception {
        return cause
    }

    /**
     * Returns the detail message for this exception.
     * @return the detail message, which may be null.
     */
    public func getMessage(): String {
        return MessageCatalog.getMessage(reasonCode)
    }

    /**
     * Returns a String representation of this exception.
     * @return a String representation of this exception.
     */
    public func toString(): String {
        var result = "${getMessage()} (${reasonCode})"
        if (let Some(str) <- cause?.toString()) {
            return "${result} - ${str}"
        }
        return result
    }
}

/**
 * This exception is thrown by the implementor of the persistence
 * interface if there is a problem reading or writing persistent data.
 */
public class MqttPersistenceException <: MqttException {
    private static let serialVersionUID: Int64 = 300

    /** Persistence is already being used by another client. */
    public static let REASON_CODE_PERSISTENCE_IN_USE: Int64 = 32200

    /**
     * Constructs a new MqttPersistenceException
     */
    public init() {
        super(REASON_CODE_CLIENT_EXCEPTION)
    }

    /**
     * Constructs a new MqttPersistenceException with the specified code
     * as the underlying reason.
     * @param reasonCode the reason code for the exception.
     */
    public init(reasonCode: Int64) {
        super(reasonCode)
    }

    /**
     * Constructs a new MqttPersistenceException with the specified
     * Throwable as the underlying reason.
     * @param cause the underlying cause of the exception.
     */
    public init(cause: Exception) {
        super(cause)
    }

    /**
     * Constructs a new MqttPersistenceException with the specified
     * Throwable as the underlying reason.
     * @param reason the reason code for the exception.
     * @param cause the underlying cause of the exception.
     */
    public init(reason: Int64, cause: Exception) {
        super(reason, cause)
    }
}

/**
 * Thrown when a client is not authorized to perform an operation, or
 * if there is a problem with the security configuration.
 */
public class MqttSecurityException <: MqttException {
    private static let serialVersionUID: Int64 = 300

    /**
     * Constructs a new MqttSecurityException with the specified code
     * as the underlying reason.
     * @param reasonCode the reason code for the exception.
     */
    public init(reasonCode: Int64) {
        super(reasonCode)
    }

    /**
     * Constructs a new MqttSecurityException with the specified
     * Throwable as the underlying reason.
     * @param cause the underlying cause of the exception.
     */
    public init(cause: Exception) {
        super(cause)
    }

    /**
     * Constructs a new MqttSecurityException with the specified
     * code and Throwable as the underlying reason.
     * @param reasonCode the reason code for the exception.
     * @param cause the underlying cause of the exception.
     */
    public init(reasonCode: Int64, cause: Exception) {
        super(reasonCode, cause)
    }
}

public class HandshakeFailedException <: Exception {
    public func toString(): String {
        "HandshakeFailedException"
    }
}

/**
 * Utility class to help create exceptions of the correct type.
 */
public class ExceptionHelper {
    // Utility classes should not have a public or default constructor.
    private init() {}

    public static func createMqttException(reasonCode: Int64): MqttException {
        if (reasonCode == MqttException.REASON_CODE_FAILED_AUTHENTICATION || reasonCode == MqttException.
            REASON_CODE_NOT_AUTHORIZED) {
            return MqttSecurityException(reasonCode)
        }
        return MqttException(reasonCode)
    }

    public static func createMqttException(cause: Exception): MqttException {
        return MqttException(cause)
    }
}
