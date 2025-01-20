/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights reserved.
 */
package mqtt4cj.mqttv3

public class DisconnectedMessageBuffer {
    private static let CLASS_NAME: String = "DisconnectedMessageBuffer"
    private let log: IMqttLogger = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, CLASS_NAME)
    private let bufLock: Monitor = Monitor() // Used to synchronise the buffer
    private let bufferOpts: DisconnectedBufferOptions
    private let buffer: ArrayList<BufferedMessage>
    private var callback: ?IDisconnectedBufferCallback = None
    private var messageDiscardedCallBack: ?IDiscardedBufferMessageCallback = None

    /*
     * init
     * @param options - DisconnectedBufferOptions
     */
    public init(options: DisconnectedBufferOptions) {
        this.bufferOpts = options
        buffer = ArrayList<BufferedMessage>()
    }

    /**
     * This will add a new message to the offline buffer, if the buffer is full and
     * deleteOldestMessages is enabled then the 0th item in the buffer will be
     * deleted and the new message will be added. If it is not enabled then an
     * MqttException will be thrown.
     *
     * @param message the MqttWireMessage that will be buffered
     * @param token   the associated MqttToken
     * @throws MqttException if the Buffer is full
     */
    public func putMessage(message: MqttWireMessage, token: ?MqttToken): Unit {
        if (let Some(v) <- token) {
            message.setToken(v)
            v.internalTok.setMessageID(message.getMessageId())
        }

        let bufferedMessage: BufferedMessage = BufferedMessage(message, token())
        synchronized(bufLock) {
            if (buffer.size < bufferOpts.getBufferSize()) {
                buffer.add(bufferedMessage)
            } else if (bufferOpts.isDeleteOldestMessages()) {
                if (messageDiscardedCallBack.isSome()) {
                    let discardedMessage: BufferedMessage = buffer[0]
                    messageDiscardedCallBack?.messageDiscarded(discardedMessage.getMessage())
                }
                buffer.remove(at: 0)
                buffer.add(bufferedMessage)
            } else {
                throw MqttException(MqttException.REASON_CODE_DISCONNECTED_BUFFER_FULL)
            }
        }
    }

    /**
     * Retrieves a message from the buffer at the given index.
     *
     * @param messageIndex the index of the message to be retrieved in the buffer
     * @return the {@link BufferedMessage}
     */
    public func getMessage(messageIndex: Int64): BufferedMessage {
        synchronized(bufLock) {
            return buffer[messageIndex]
        }
    }

    /**
     * Removes a message from the buffer
     *
     * @param messageIndex the index of the message to be deleted in the buffer
     */
    public func deleteMessage(messageIndex: Int64): Unit {
        synchronized(bufLock) {
            buffer.remove(at: messageIndex)
        }
    }

    /**
     * Returns the number of messages currently in the buffer
     *
     * @return The count of messages in the buffer
     */
    public func getMessageCount(): Int64 {
        synchronized(bufLock) {
            return buffer.size
        }
    }

    /**
     * Flushes the buffer of messages into an open connection
     */
    public func run(): Unit {
        let methodName: String = "run"
        // @TRACE 516=Restoring all buffered messages.
        log.trace(CLASS_NAME, methodName, "516")
        while (getMessageCount() > 0) {
            try {
                let bufferedMessage: BufferedMessage = getMessage(0)
                callback?.publishBufferedMessage(bufferedMessage)
                // Publish was successful, remove message from buffer.
                deleteMessage(0)
            } catch (ex: MqttException) {
                if (ex.getReasonCode() == MqttException.REASON_CODE_MAX_INFLIGHT) {
                    // If we get the max_inflight condition, try again after a short
                    // interval to allow more messages to be completely sent.
                    try {
                        sleep(Duration.millisecond * 100)
                    } catch (_: Exception) {
                    }
                } else {
                    // Error occurred attempting to publish buffered message likely because the
                    // client is not connected
                    // @TRACE 519=Error occurred attempting to publish buffered message due to disconnect. Exception: {0}:{1}.
                    log.trace(CLASS_NAME, methodName, "519", [ex.getReasonCode(), ex.getMessage()])
                    break
                }
            }
        }
    }

    /*
     * setPublishCallback
     * @param callback - IDisconnectedBufferCallback
     */
    public func setPublishCallback(callback: IDisconnectedBufferCallback): Unit {
        this.callback = callback
    }

    /*
     * isPersistBuffer
     * @param Bool
     */
    public func isPersistBuffer(): Bool {
        return bufferOpts.isPersistBuffer()
    }

    /*
     * setMessageDiscardedCallBack
     * @param callback - IDiscardedBufferMessageCallback
     */
    public func setMessageDiscardedCallBack(callback: IDiscardedBufferMessageCallback): Unit {
        this.messageDiscardedCallBack = callback
    }
}

/**
 * Holds the set of options that govern the behaviour
 * of Offline (or Disconnected) buffering of messages
 */
public class DisconnectedBufferOptions {
    /**
     * The default size of the disconnected buffer
     */
    public static let DISCONNECTED_BUFFER_SIZE_DEFAULT = 5000
    public static let DISCONNECTED_BUFFER_ENABLED_DEFAULT = false
    public static let PERSIST_DISCONNECTED_BUFFER_DEFAULT = false
    public static let DELETE_OLDEST_MESSAGES_DEFAULT = false

    private var bufferSize = DISCONNECTED_BUFFER_SIZE_DEFAULT
    private var bufferEnabled = DISCONNECTED_BUFFER_ENABLED_DEFAULT
    private var persistBuffer = PERSIST_DISCONNECTED_BUFFER_DEFAULT
    private var deleteOldestMessages = DELETE_OLDEST_MESSAGES_DEFAULT

    /**
     * Constructs a new DisconnectedBufferOptions object using the default values.
     * The defaults are:
     *   The disconnected buffer is disabled
     *   The buffer holds 5000 messages
     *   The buffer is not persisted
     *   Once the buffer is full, old messages are not deleted
     * More information about these values can be found in the setter methods.
     */
    public init() {
        // Do Nothing.
    }

    /*
     * getBufferSize
     * @param Int64
     */
    public func getBufferSize(): Int64 {
        return bufferSize
    }

    /*
     * setBufferSize
     * @param bufferSize - Int64
     */
    public func setBufferSize(bufferSize: Int64): Unit {
        if (bufferSize < 1) {
            throw IllegalArgumentException()
        }
        this.bufferSize = bufferSize
    }

    /*
     * isBufferEnabled
     * @return Bool
     */
    public func isBufferEnabled(): Bool {
        return bufferEnabled
    }

    /*
     * setBufferEnabled
     * @param bufferEnabled - Bool
     */
    public func setBufferEnabled(bufferEnabled: Bool): Unit {
        this.bufferEnabled = bufferEnabled
    }

    /*
     * isPersistBuffer
     * @return Bool
     */
    public func isPersistBuffer(): Bool {
        return persistBuffer
    }

    /*
     * setPersistBuffer
     * @param persistBuffer - Bool
     */
    public func setPersistBuffer(persistBuffer: Bool): Unit {
        this.persistBuffer = persistBuffer
    }

    /*
     * isDeleteOldestMessages
     * @return Bool
     */
    public func isDeleteOldestMessages(): Bool {
        return deleteOldestMessages
    }

    /*
     * setDeleteOldestMessages
     * @param deleteOldestMessages - Bool
     */
    public func setDeleteOldestMessages(deleteOldestMessages: Bool): Unit {
        this.deleteOldestMessages = deleteOldestMessages
    }
}

/**
 * A BufferedMessage contains an MqttWire Message and token
 * it allows both message and token to be buffered when the client
 * is in resting state
 */
public class BufferedMessage {
    private let message: MqttWireMessage
    private let token: MqttToken

    /*
     * init
     * @param message - MqttWireMessage
     * @param token - MqttToken
     */
    public init(message: MqttWireMessage, token: MqttToken) {
        this.message = message
        this.token = token
    }

    /*
     * getMessage
     * @return MqttWireMessage - MqttWireMessage
     */
    public func getMessage(): MqttWireMessage {
        return message
    }

    /*
     * getToken
     * @return MqttToken - MqttToken
     */
    public func getToken(): MqttToken {
        return token
    }
}
