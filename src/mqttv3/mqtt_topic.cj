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

    public init(name: String, comms: ClientComms) {
        this.comms = comms
        this.name = name
    }

    public func publish(payload: Array<UInt8>, qos: Int64, retained: Bool): MqttDeliveryToken {
        var message = MqttMessage(payload)
        message.setQos(qos)
        message.setRetained(retained)
        return this.publish(message)
    }

    public func publish(message: MqttMessage): MqttDeliveryToken {
        var token = MqttDeliveryToken("comms.getClient().getClientId()")
        token.setMessage(message)
        comms.sendNoWait(createPublish(message), token)
        token.internalTok.waitUntilSent()
        return token
    }

    public func getName(): String {
        return name
    }

    private func createPublish(message: MqttMessage): MqttPublish {
        return MqttPublish(this.getName(), message)
    }

    public func toString(): String {
        return getName()
    }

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
