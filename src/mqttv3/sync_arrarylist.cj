/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

public class SyncList<T> <: Collection<T> {
    private let lock = ReentrantMutex()
    private let list: ArrayList<T>

    public init() {
        synchronized(lock) {
            this.list = ArrayList<T>()
        }
    }
    public init(capacity: Int64) {
        synchronized(lock) {
            this.list = ArrayList<T>(capacity)
        }
    }
    public init(elements: Array<T>) {
        synchronized(lock) {
            this.list = ArrayList<T>(elements)
        }
    }
    public init(elements: Collection<T>) {
        synchronized(lock) {
            this.list = ArrayList<T>(elements)
        }
    }
    public init(size: Int64, initElement: (Int64) -> T) {
        synchronized(lock) {
            this.list = ArrayList<T>(size, initElement)
        }
    }
    public func isEmpty(): Bool {
        synchronized(lock) {
            this.list.isEmpty()
        }
    }
    public prop size: Int64 {
        get() {
            synchronized(lock) {
                return this.list.size
            }
        }
    }
    public func get(index: Int64): Option<T> {
        synchronized(lock) {
            return this.list.get(index)
        }
    }
    public func insert(index: Int64, element: T): Unit {
        synchronized(lock) {
            return this.list.insert(index, element)
        }
    }
    public func append(element: T): Unit {
        synchronized(lock) {
            return this.list.append(element)
        }
    }
    public func remove(index: Int64): T {
        synchronized(lock) {
            return this.list.remove(index)
        }
    }
    public func removeIf(predicate: (T) -> Bool): Unit {
        synchronized(lock) {
            return this.list.removeIf(predicate)
        }
    }
    public func clear(): Unit {
        synchronized(lock) {
            return this.list.clear()
        }
    }
    public func iterator(): Iterator<T> {
        synchronized(lock) {
            this.list.iterator()
        }
    }
}
