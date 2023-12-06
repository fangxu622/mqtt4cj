/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

/**
   Represents an object used to pass data to be persisted across the MqttClientPersistence interface.

   When data is passed across the interface the header and payload are separated, so that unnecessary message copies may be avoided.
   For example, if a 10 MB payload was published it would be inefficient to create a byte array a few bytes larger than 10 MB and copy the MQTT message header and payload into a contiguous byte array.

   When the request to persist data is made a separate byte array and offset is passed for the header and payload.
   Only the data between offset and length need be persisted.
   So for example, a message to be persisted consists of a header byte array starting at offset 1 and length 4, plus a payload byte array starting at offset 30 and length 40000.
   There are three ways in which the persistence implementation may return data to the client on recovery:

   - It could return the data as it was passed in originally, with the same byte arrays and offsets.
   - It could safely just persist and return the bytes from the offset for the specified length.
   For example, return a header byte array with offset 0 and length 4, plus a payload byte array with offset 0 and length 40000
   - It could return the header and payload as a contiguous byte array with the header bytes preceeding the payload.
   The contiguous byte array should be set as the header byte array, with the payload byte array being null.
   For example, return a single byte array with offset 0 and length 40004.
   This is useful when recovering from a file where the header and payload could be written as a contiguous stream of bytes.
 */
public interface MqttPersistable {
    /**
     * Returns the header bytes in an array.
     * The bytes start at getHeaderOffset() and continue for getHeaderLength().
     * @return the header bytes.
     * @throws MqttPersistenceException if an error occurs getting the Header Bytes
     */
    func getHeaderBytes(): Array<UInt8>

    /**
     * Returns the length of the header.
     * @return the header length
     * @throws MqttPersistenceException if an error occurs getting the Header length
     */
    func getHeaderLength(): Int64

    /**
     * Returns the offset of the header within the byte array returned by getHeaderBytes().
     * @return the header offset.
     * @throws MqttPersistenceException if an error occurs getting the Header offset
     *
     */
    func getHeaderOffset(): Int64

    /**
     * Returns the payload bytes in an array.
     * The bytes start at getPayloadOffset() and continue for getPayloadLength().
     * @return the payload bytes.
     * @throws MqttPersistenceException if an error occurs getting the Payload Bytes
     */
    func getPayloadBytes(): Array<UInt8>

    /**
     * Returns the length of the payload.
     * @return the payload length.
     * @throws MqttPersistenceException if an error occurs getting the Payload length
     */
    func getPayloadLength(): Int64

    /**
     * Returns the offset of the payload within the byte array returned by getPayloadBytes().
     * @return the payload offset.
     * @throws MqttPersistenceException if an error occurs getting the Payload Offset
     */
    func getPayloadOffset(): Int64
}

public class MqttPersistentData <: MqttPersistable {
    // Message key
    private let key: String

    // Message header
    private let header: Array<Byte>
    private let hOffset: Int
    private let hLength: Int

    // Message payload
    private let payload: Array<Byte>
    private let pOffset: Int
    private let pLength: Int

    /**
     * Construct a data object to pass across the MQTT client persistence interface.
     *
     * When this Object is passed to the persistence implementation the key is used by the client to identify the persisted data to which further update or deletion requests are targeted.
     * When this Object is created for returning to the client when it is recovering its state from persistence the key is not required to be set.
     * The client can determine the key from the data.
     * @param key     The key which identifies this data
     * @param header  The message header
     * @param hOffset The start offset of the header bytes in header.
     * @param hLength The length of the header in the header bytes array.
     * @param payload The message payload
     * @param pOffset The start offset of the payload bytes in payload.
     * @param pLength The length of the payload in the payload bytes array when persisting the message.
     */
    public init(
        key: String,
        header: Array<Byte>,
        hOffset: Int,
        hLength: Int,
        payload: ?Array<Byte>,
        pOffset: ?Int,
        pLength: ?Int
    ) {
        this.key = key
        this.header = header.clone()
        this.hOffset = hOffset
        this.hLength = hLength
        this.payload = payload?.clone() ?? EMPTY_BYTE_ARRAY
        this.pOffset = pOffset ?? 0
        this.pLength = pLength ?? 0
    }

    public func getKey(): String {
        return key
    }

    public func getHeaderBytes(): Array<Byte> {
        return header
    }

    public func getHeaderLength() {
        return hLength
    }

    public func getHeaderOffset() {
        return hOffset
    }

    public func getPayloadBytes(): Array<Byte> {
        return payload
    }

    public func getPayloadLength() {
        return pLength
    }

    public func getPayloadOffset() {
        return pOffset
    }
}

/**
   Represents a persistent data store, used to store outbound and inbound messages while they are in flight, enabling delivery to the QoS specified. You can specify an implementation of this interface using MqttClient.MqttClient(String, String, MqttClientPersistence), which the MqttClient will use to persist QoS 1 and 2 messages.

   If the methods defined throw the MqttPersistenceException then the state of the data persisted should remain as prior to the method being called.
   For example, if put(String, MqttPersistable) throws an exception at any point then the data will be assumed to not be in the persistent store. Similarly if remove(String) throws an exception then the data will be assumed to still be held in the persistent store.

   It is up to the persistence interface to log any exceptions or error information which may be required when diagnosing a persistence failure.
 */
public interface MqttClientPersistence <: Resource {
    /**
     * Initialise the persistent store.
     * If a persistent store exists for this client ID then open it, otherwise create a new one.
     * If the persistent store is already open then just return.
     * An application may use the same client ID to connect to many different servers, so the client ID in conjunction with the connection will uniquely identify the persistence store required.
     *
     * @param clientId The client for which the persistent store should be opened.
     * @param serverURI The connection as:String specified when the MQTT client instance was created.
     * @throws MqttPersistenceException if there was a problem opening the persistent store.
     */
    func open(clientId: String, serverURI: String): Unit

    /**
     * Close the persistent store that was previously opened.
     * This will be called when a client application disconnects from the broker.
     * @throws MqttPersistenceException if an error occurs closing the persistence store.
     */
    func close(): Unit

    /**
     * Puts the specified data into the persistent store.
     * @param key the key for the data, which will be used later to retrieve it.
     * @param persistable the data to persist
     * @throws MqttPersistenceException if there was a problem putting the data into the persistent store.
     */
    func put(key: String, persistable: MqttPersistable): Unit

    /**
     * Gets the specified data out of the persistent store.
     * @param key the key for the data, which was used when originally saving it.
     * @return the un-persisted data
     * @throws MqttPersistenceException if there was a problem getting the data from the persistent store.
     */
    func get(key: String): MqttPersistable

    /**
     * Remove the data for the specified key.
     * @param key The key for the data to remove
     * @throws MqttPersistenceException if there was a problem removing the data.
     */
    func remove(key: String): Unit

    /**
     * Returns an Enumeration over the keys in this persistent data store.
     * @return an enumeration of {@link String} objects.
     * @throws MqttPersistenceException if there was a problem getting they keys
     */
    func keys(): Iterator<String>

    /**
     * Clears persistence, so that it no longer contains any persisted data.
     * @throws MqttPersistenceException if there was a problem clearing all data from the persistence store
     */
    func clear(): Unit

    /**
     * Returns whether or not data is persisted using the specified key.
     * @param key the key for data, which was used when originally saving it.
     * @return True if the persistence store contains the key
     * @throws MqttPersistenceException if there was a problem checking whether they key existed.
     */
    func containsKey(key: String): Bool
}

/**
 * Persistence that uses memory
 *
 * In cases where reliability is not required across client or device
 * restarts memory this memory persistence can be used. In cases where
 * reliability is required like when clean session is set to false
 * then a non-volatile form of persistence should be used.
 *
 */
public class MemoryPersistence <: MqttClientPersistence {
    private var data: ?HashMap<String, MqttPersistable> = None

    /*
     * @see mqttv3.MqttClientPersistence#close()
     */
    public func close(): Unit {
        data?.clear()
        data = None
    }
    public func isClosed(): Bool {
        data.isNone()
    }

    /*
     * @see mqttv3.MqttClientPersistence#keys()
     */
    public func keys(): Iterator<String> {
        checkIsOpen()
        return data().keys() |> skip<String>(0)
    }

    /*
     * @see mqttv3.MqttClientPersistence#get(String)
     */
    public func get(key: String): MqttPersistable {
        checkIsOpen()
        return data.getOrThrow()[key]
    }

    /*
     * @see mqttv3.MqttClientPersistence#open(String, String)
     */
    public func open(_: String, _: String): Unit {
        this.data = HashMap<String, MqttPersistable>()
    }

    /*
     * @see mqttv3.MqttClientPersistence#put(String, MqttPersistable)
     */
    public func put(key: String, persistable: MqttPersistable): Unit {
        checkIsOpen()
        data?.put(key, persistable)
    }

    /*
     * @see mqttv3.MqttClientPersistence#remove(String)
     */
    public func remove(key: String): Unit {
        checkIsOpen()
        data?.remove(key)
    }

    /*
     * @see mqttv3.MqttClientPersistence#clear()
     */
    public func clear(): Unit {
        checkIsOpen()
        data?.clear()
    }

    /*
     * @see mqttv3.MqttClientPersistence#containsKey(String)
     */
    public func containsKey(key: String): Bool {
        checkIsOpen()
        return data().contains(key)
    }

    /**
     * Checks whether the persistence has been opened.
     * @throws MqttPersistenceException if the persistence has not been opened.
     */
    private func checkIsOpen(): Unit {
        data.getOrThrow { => MqttPersistenceException()}
    }
}

/**
 * An implementation of the {@link MqttClientPersistence} interface that provides
 * file based persistence.
 *
 * A directory is specified when the Persistence object is created. When the persistence
 * is then opened (see {@link #open(String, String)}), a sub-directory is made beneath the base
 * for this client ID and connection key. This allows one persistence base directory
 * to be shared by multiple clients.
 *
 * The sub-directory's name is created from a concatenation of the client ID and connection key
 * with any instance of '/', '\\', ':' or ' ' removed.
 */
public class MqttDefaultFilePersistence <: MqttClientPersistence {
    private static let MESSAGE_FILE_EXTENSION: String = ".msg"
    private static let MESSAGE_BACKUP_FILE_EXTENSION: String = ".bup"
    private static let LOCK_FILENAME: String = ".lck"
    private let dataDir: Path

    private var clientDir: ?Path = None
    private var fileLock: ?FileLock = None
    private let lock = ReentrantMutex()
    private static let FILENAME_FILTER: (FileInfo) -> Bool = {
        info: FileInfo => info.path.fileName().endsWith(MESSAGE_FILE_EXTENSION)
    }
    private static let BUP_FILTER: (FileInfo) -> Bool = {
        info: FileInfo => info.path.fileName().endsWith(MESSAGE_BACKUP_FILE_EXTENSION)
    }
    public init() {
        this(".")
    }

    /**
     * Create an file-based persistent data store within the specified directory.
     * @param directory the directory to use.
     */
    public init(directory: String) {
        this.dataDir = Path(directory)
    }

    public func open(clientId: String, theConnection: String): Unit {
        if (File.exists(dataDir)) {
            throw MqttPersistenceException()
        }
        if (!Directory.exists(dataDir)) {
            try {
                Directory.create(dataDir)
            } catch (_) {
                throw MqttPersistenceException()
            }
        }
        if (!FileInfo(dataDir).canWrite()) {
            throw MqttPersistenceException()
        }
        let keyBuffer: StringBuilder = StringBuilder()
        for (c in clientId.runes() where isSafeChar(c)) {
            keyBuffer.append(c)
        }
        keyBuffer.append("-")
        for (c in theConnection.runes() where isSafeChar(c)) {
            keyBuffer.append(c)
        }
        synchronized(lock) {
            let key: String = keyBuffer.toString()
            let clientDirPath = dataDir.join(key)
            if (!Directory.exists(clientDirPath)) {
                Directory.create(clientDirPath)
            }
            this.clientDir = clientDirPath

            try {
                fileLock?.release()
                fileLock = FileLock(clientDir(), LOCK_FILENAME)
            } catch (e: Exception) {
                LOGGER.trace("MqttDefaultFilePersistence", "open", "Exception", None, e)
                throw MqttPersistenceException(MqttPersistenceException.REASON_CODE_PERSISTENCE_IN_USE)
            }

            // Scan the directory for .backup files. These will
            // still exist if the JVM exited during addMessage, before
            // the new message was written to disk and the backup removed.
            restoreBackups(clientDir())
        }
    }

    /**
     * Checks whether the persistence has been opened.
     * @throws MqttPersistenceException if the persistence has not been opened.
     */
    private func checkIsOpen(): Unit {
        clientDir.getOrThrow { => MqttPersistenceException()}
    }
    public func close(): Unit {
        synchronized(lock) {
            this.fileLock?.release()
            if (getFiles().size == 0) {
                Directory.delete(clientDir())
            }
            clientDir = None
        }
    }
    public func isClosed(): Bool {
        clientDir.isNone()
    }

    /**
     * Writes the specified persistent data to the previously specified persistence directory.
     * This method uses a safe overwrite policy to ensure IO errors do not lose messages.
     * @param message The {@link MqttPersistable} message to be persisted
     * @throws MqttPersistenceException if an exception occurs whilst persisting the message
     */
    public func put(key: String, message: MqttPersistable): Unit {
        checkIsOpen()
        let path: Path = clientDir().join(key + MESSAGE_FILE_EXTENSION)
        let backupPath: Path = clientDir().join(key + MESSAGE_FILE_EXTENSION + MESSAGE_BACKUP_FILE_EXTENSION)

        if (File.exists(path)) {
            // Backup the existing file so the overwrite can be rolled-back
            File.move(path, backupPath, true)
        }

        try (fos = File(path, CreateOrTruncate(false))) {
            fos.write(message.getHeaderBytes()[message.getHeaderOffset()..message.getHeaderLength()])
            if (message.getPayloadBytes().size > 0) {
                fos.write(message.getPayloadBytes()[message.getPayloadOffset()..message.getPayloadLength()])
            }
            fos.flush()
            if (File.exists(backupPath)) {
                // The write has completed successfully, delete the backup 
                File.delete(backupPath)
            }
        } catch (e: Exception) {
            throw MqttPersistenceException(e)
        } finally {
            if (File.exists(backupPath)) {
                // The write has failed - restore the backup
                File.move(backupPath, path, true)
            }
        }
    }
    public func get(key: String): MqttPersistable {
        checkIsOpen()
        try {
            let path: Path = clientDir().join(key + MESSAGE_FILE_EXTENSION)
            let data: Array<Byte> = File.readFrom(path)
            varifyBytes(data)
            return MqttPersistentData(key, data, 0, data.size, None, 0, 0)
        } catch (e: Exception) {
            throw MqttPersistenceException(e)
        }
    }
    private func varifyBytes(_: Array<Byte>): Unit {
        // let str = String.fromUtf8(bytes)
        // MqttWireMessage.validateUTF8String(str)
    }

    /**
     * Deletes the data with the specified key from the previously specified persistence directory.
     */
    public func remove(key: String): Unit {
        checkIsOpen()
        let path: Path = clientDir().join(key + MESSAGE_FILE_EXTENSION)
        if (File.exists(path)) {
            File.delete(path)
        }
    }

    /**
     * Returns all of the persistent data from the previously specified persistence directory.
     * @return all of the persistent data from the persistence directory.
     * @throws MqttPersistenceException if an exception is thrown whilst getting the keys
     */
    public func keys(): Iterator<String> {
        checkIsOpen()
        let files: Array<FileInfo> = getFiles()
        return files |>
            map<FileInfo, String> {
            info =>
            let name = info.path.fileName()
            let size = name.size - MESSAGE_FILE_EXTENSION.size
            name[..size]
        }
    }
    private func getFiles(): Array<FileInfo> {
        checkIsOpen()
        let files: Array<FileInfo> = Directory(clientDir()).files() |> filter<FileInfo>(FILENAME_FILTER) |> collectArray
        return files
    }
    private func isSafeChar(c: Char): Bool {
        return c.isLetter() || c.isNumber() || c == '-' || c == '_'
    }

    /**
     * Identifies any backup files in the specified directory and restores them
     * to their original file. This will overwrite any existing file of the same
     * name. This is safe as a stray backup file will only exist if a problem
     * occurred whilst writing to the original file.
     * @param dir The directory in which to scan and restore backups
     */
    private func restoreBackups(dir: Path): Unit {
        Directory(dir).files() |> filter<FileInfo>(BUP_FILTER) |>
            forEach<FileInfo> {
            info =>
            let name = info.path.fileName()
            let len = name.size - MESSAGE_BACKUP_FILE_EXTENSION.size
            let originalFilePath: Path = dir.join(name[..len])
            File.move(info.path, originalFilePath, true)
        }
    }
    public func containsKey(key: String): Bool {
        checkIsOpen()
        let path: Path = clientDir().join(key + MESSAGE_FILE_EXTENSION)
        return File.exists(path)
    }

    public func clear(): Unit {
        checkIsOpen()
        let files: Array<FileInfo> = getFiles()
        for (file in files) {
            File.delete(file.path)
        }
        if (let Some(true) <- this.fileLock?.isClosed()) {
            Directory.delete(clientDir())
        }
    }
}

class FileLock {
    private let lockFile: Path
    public init(dir: Path, lockFileName: String) {
        this.lockFile = dir.join(lockFileName)
        try {
            LOGGER.debug("FileLock", "FileLock", "${lockFile} ${File.exists(lockFile)}")
            File.create(lockFile).close()
        } catch (e: Exception) {
            LOGGER.trace("FileLock", "FileLock", "Exception ${lockFile}", None, e)
            throw Exception("Problem obtaining file lock")
        }
    }
    public func release(): Unit {
        try {
            LOGGER.debug("FileLock", "release", "${lockFile} ${File.exists(lockFile)}")
            File.delete(lockFile)
        } catch (e: Exception) {
            LOGGER.trace("FileLock", "release", "${lockFile} ${e}")
        }
    }
    public func isClosed(): Bool {
        !File.exists(lockFile)
    }
}
