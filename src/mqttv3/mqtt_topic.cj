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

    public func getName(): String {
        return name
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
            let topicBool = topicString.contains(MULTI_LEVEL_WILDCARD) &&
                !topicString.endsWith(MULTI_LEVEL_WILDCARD_PATTERN)
            if (topicBool) {
                throw IllegalArgumentException("Invalid usage of multi-level wildcard in topic string: " + topicString)
            }

            validateSingleLevelWildcard(topicString)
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
            }

            if (i + 1 < length) {
                next = chars[i + 1]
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
}
