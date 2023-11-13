/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */

package mqttv3

/**
 * MultiByteInteger
 */
public class MultiByteInteger {
    private let value: Int64
    private let length: Int64

    public init(value: Int64, length: Int64) {
        this.value = value
        this.length = length
    }

    public func getEncodedLength(): Int64 {
        return length
    }

    public func getValue(): Int64 {
        return value
    }
}
