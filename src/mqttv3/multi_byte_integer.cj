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

    /*
     * init
     * @param value - Int64
     * @param length - Int64
     */
    public init(value: Int64, length: Int64) {
        this.value = value
        this.length = length
    }

    /**
     * @return the number of bytes read when decoding this MBI.
     */
    public func getEncodedLength(): Int64 {
        return length
    }

    /**
     * @return the value of this MBI.
     */
    public func getValue(): Int64 {
        return value
    }
}
