/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

public class MqttTopic {
    public static let TOPIC_LEVEL_SEPARATOR: String = "/"

    public static let MULTI_LEVEL_WILDCARD: String = "#"

    public static let SINGLE_LEVEL_WILDCARD: String = "+"

    public static let MULTI_LEVEL_WILDCARD_PATTERN: String = TOPIC_LEVEL_SEPARATOR + MULTI_LEVEL_WILDCARD

    public static let TOPIC_WILDCARDS: String = MULTI_LEVEL_WILDCARD + SINGLE_LEVEL_WILDCARD

    public static let MIN_TOPIC_LEN: Int64 = 1

    public static let MAX_TOPIC_LEN: Int64 = 65535

    public static let NUL: Char = '\u{0000}'

    private let comms: ClientComms

    private let name: String

    /**
     * @param name
     *            The Name of the topic
     * @param comms
     *            The ClientComms
     */
    public init(name: String, comms: ClientComms) {
        this.comms = comms
        this.name = name
    }

    /**
     * Publishes a message on the topic. This is a convenience method, which will
     * create a new {@link MqttMessage} object with a byte array payload and the
     * specified QoS, and then publish it. All other values in the message will be
     * set to the defaults.
     * 
     * @param payload
     *            the byte array to use as the payload
     * @param qos
     *            the Quality of Service. Valid values are 0, 1 or 2.
     * @param retained
     *            whether or not this message should be retained by the server.
     * @return {@link MqttDeliveryToken}
     * @throws MqttException
     *             If an error occurs publishing the message
     * @throws MqttPersistenceException
     *             If an error occurs persisting the message
     * @throws IllegalArgumentException
     *             if value of QoS is not 0, 1 or 2.
     * @see #publish(MqttMessage)
     * @see MqttMessage#setQos(int)
     * @see MqttMessage#setRetained(boolean)
     */
    public func publish(payload: Array<UInt8>, qos: Int64, retained: Bool): MqttDeliveryToken {
        var message = MqttMessage(payload)
        message.setQos(qos)
        message.setRetained(retained)
        return this.publish(message)
    }

    /**
     * Publishes the specified message to this topic, but does not wait for delivery
     * of the message to complete. The returned {@link MqttDeliveryToken token} can
     * be used to track the delivery status of the message. Once this method has
     * returned cleanly, the message has been accepted for publication by the
     * client. Message delivery will be completed in the background when a
     * connection is available.
     *
     * @param message
     *            the message to publish
     * @return an MqttDeliveryToken for tracking the delivery of the message
     * @throws MqttException
     *             if an error occurs publishing the message
     * @throws MqttPersistenceException
     *             if an error occurs persisting the message
     */
    public func publish(message: MqttMessage): MqttDeliveryToken {
        var token = MqttDeliveryToken(comms.getClient().getClientId())
        token.setMessage(message)
        comms.sendNoWait(createPublish(message), token)
        token.internalTok.waitUntilSent()
        return token
    }

    /**
     * Returns the name of the queue or topic.
     *
     * @return the name of this destination.
     */
    public func getName(): String {
        return name
    }

    /**
     * Create a PUBLISH packet from the specified message.
     */
    private func createPublish(message: MqttMessage): MqttPublish {
        return MqttPublish(this.getName(), message)
    }

    /**
     * Returns a string representation of this topic.
     * 
     * @return a string representation of this topic.
     */
    public func toString(): String {
        return getName()
    }

    /**
     * Validate the topic name or topic filter
     *
     * @param topicString
     *            topic name or filter
     * @param wildcardAllowed
     *            true if validate topic filter, false otherwise
     * @throws IllegalArgumentException
     *             if the topic is invalid
     */
    public static func validate(topicString: String, wildcardAllowed: Bool): Unit {
        var topicLen = topicString.toArray().size

        if (topicLen < MIN_TOPIC_LEN || topicLen > MAX_TOPIC_LEN) {
            throw IllegalArgumentException(
                "Invalid topic length, should be in range[${MIN_TOPIC_LEN}, ${MAX_TOPIC_LEN}]!")
        }

        if (wildcardAllowed) {
            // Only # or +
            if (topicString == MULTI_LEVEL_WILDCARD || topicString == SINGLE_LEVEL_WILDCARD) {
                return
            }
            let count: Int64 = topicString.count(MULTI_LEVEL_WILDCARD)
            let topicBool = topicString.contains(MULTI_LEVEL_WILDCARD) &&
                !topicString.endsWith(MULTI_LEVEL_WILDCARD_PATTERN)
            if (count > 1 || topicBool) {
                throw IllegalArgumentException("Invalid usage of multi-level wildcard in topic string: " + topicString)
            }

            validateSingleLevelWildcard(topicString)
            return
        }

        if (topicString.contains(MULTI_LEVEL_WILDCARD) || topicString.contains(SINGLE_LEVEL_WILDCARD)) {
            throw IllegalArgumentException("The topic name MUST NOT contain any wildcard characters (#+)")
        }
    }

    private static func validateSingleLevelWildcard(topicString: String): Unit {
        let singleLevelWildcardChar: Char = SINGLE_LEVEL_WILDCARD.toRuneArray()[0]
        let topicLevelSeparatorChar: Char = TOPIC_LEVEL_SEPARATOR.toRuneArray()[0]

        let chars: Array<Char> = topicString.toRuneArray()
        let length: Int64 = chars.size
        var prev: Char = NUL
        var next: Char = NUL
        for (i in 0..length) {
            if (i - 1 >= 0) {
                prev = chars[i - 1]
            } else {
                prev = NUL
            }

            if (i + 1 < length) {
                next = chars[i + 1]
            } else {
                next = NUL
            }
            if (chars[i] == singleLevelWildcardChar) {
                // prev and next can be only '/' or none
                if (prev != topicLevelSeparatorChar && prev != NUL || next != topicLevelSeparatorChar && next != NUL) {
                    throw IllegalArgumentException(
                        "Invalid usage of single-level wildcard in topic string '${topicString}'!")
                }
            }
        }
    }

    /**
     * Check the supplied topic name and filter match
     *
     * @param topicFilter
     *            topic filter: wildcards allowed
     * @param topicName
     *            topic name: wildcards not allowed
     * @return true if the topic matches the filter
     * @throws IllegalArgumentException
     *             if the topic name or filter is invalid
     */
    public static func isMatched(topicFilter: String, topicName: String): Bool {
        var topicPos: Int64 = 0
        var filterPos: Int64 = 0
        let topicNameRune = topicName.toRuneArray()
        let topicFilterRune = topicFilter.toRuneArray()
        let topicLen = topicNameRune.size
        let filterLen = topicFilterRune.size

        MqttTopic.validate(topicFilter, true)
        MqttTopic.validate(topicName, false)

        if (topicFilter == topicName) {
            return true
        }

        while (filterPos < filterLen && topicPos < topicLen) {
            if (topicFilterRune[filterPos] == '#') {
                /*
                 * next 'if' will break when topicFilter = topic/# and topicName topic/A/,
                 * but they are matched
                 */
                topicPos = topicLen
                filterPos = filterLen
                break;
            }

            if (topicNameRune[topicPos] == '/' && topicFilterRune[filterPos] != '/') {
                break
            }

            if (topicFilterRune[filterPos] != '+' && topicFilterRune[filterPos] != '#' && topicFilterRune[filterPos] !=
                topicNameRune[topicPos]) {
                break
            }

            if (topicFilterRune[filterPos] == '+') { // skip until we meet the next separator, or end of string
                var nextpos: Int64 = topicPos + 1
                while (nextpos < topicLen && topicNameRune[nextpos] != '/') {
                    topicPos++
                    nextpos = topicPos + 1
                }
            }
            filterPos++
            topicPos++
        }

        if ((topicPos == topicLen) && (filterPos == filterLen)) {
            return true
        } else {
            if ((filterLen - filterPos > 0) && (topicPos == topicLen)) {
                if (topicNameRune[topicPos - 1] == '/' && topicFilterRune[filterPos] == '#') {
                    return true
                }

                if (filterLen - filterPos > 1 && topicFilterRune[filterPos..filterPos + 2] == "/#".toRuneArray()) {
                    return true
                }
            }
        }
        return false
    }
}
