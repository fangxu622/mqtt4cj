/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

/**
 * countingInputStream
 */
public class ClientState {
    private static let CLASS_NAME: String = "ClientState"
    private var log: Logger = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, CLASS_NAME)
    private static let PERSISTENCE_SENT_PREFIX: String = "s-"
    private static let PERSISTENCE_SENT_BUFFERED_PREFIX: String = "sb-"
    private static let PERSISTENCE_CONFIRMED_PREFIX: String = "sc-"
    private static let PERSISTENCE_RECEIVED_PREFIX: String = "r-"
    private static let MIN_MSG_ID: Int64 = 1
    private static let MAX_MSG_ID: Int64 = 65535 // Highest possible MQTT message ID to use
    private var nextMsgId: Int64 = MIN_MSG_ID - 1 // The next available message ID to use
    private var inUseMsgIds: ConcurrentHashMap<Int64, Int64> //并发

    private var pendingMessages: SyncList<MqttWireMessage> = SyncList<MqttWireMessage>() //并发
    private var pendingFlows: SyncList<MqttWireMessage> //并发

    private var tokenStore: CommsTokenStore
    private var clientComms: ClientComms
    private var callback: ?CommsCallback = None
    private var keepAliveNanos: Duration = Duration.nanosecond * 0
    private var cleanSession: Bool = false
    private var persistence: MqttClientPersistence
    private var highResolutionTimer: HighResolutionTimer

    private var maxInflight: Int64 = 0
    private var actualInFlight: Int64 = 0
    private var inFlightPubRels: Int64 = 0

    private let queueLock: Monitor = Monitor()
    private let quiesceLock: Monitor = Monitor()
    private var quiescing: Bool = false

    private var lastOutboundActivity: Duration = Duration.nanosecond * 0
    private var lastInboundActivity: Duration = Duration.nanosecond * 0
    private var lastPing: Duration = Duration.nanosecond * 0
    private var pingCommand: MqttWireMessage
    private let pingOutstandingLock: ReentrantMutex = ReentrantMutex()
    private var pingOutstanding: Int64 = 0

    private var connected_p: Bool = false

    private var outboundQoS2: ConcurrentHashMap<Int64, MqttWireMessage> //并发
    private var outboundQoS1: ConcurrentHashMap<Int64, MqttWireMessage> //并发
    private var outboundQoS0: ConcurrentHashMap<Int64, MqttWireMessage> //并发
    private var inboundQoS2: ConcurrentHashMap<Int64, MqttWireMessage> //并发

    private let lock = ReentrantMutex()

    private var pingSender: MqttPingSender

    public init(
        persistence: MqttClientPersistence,
        tokenStore: CommsTokenStore,
        callback: ?CommsCallback,
        clientComms: ClientComms,
        pingSender: MqttPingSender,
        highResolutionTimer: HighResolutionTimer
    ) {
        //log.setResourceName(clientComms.getClient().getClientId())
        log.trace(CLASS_NAME, "<Init>", "")

        inUseMsgIds = ConcurrentHashMap<Int64, Int64>()
        pendingFlows = SyncList<MqttWireMessage>()
        outboundQoS2 = ConcurrentHashMap<Int64, MqttWireMessage>()
        outboundQoS1 = ConcurrentHashMap<Int64, MqttWireMessage>()
        outboundQoS0 = ConcurrentHashMap<Int64, MqttWireMessage>()
        inboundQoS2 = ConcurrentHashMap<Int64, MqttWireMessage>()
        pingCommand = MqttPingReq()
        inFlightPubRels = 0
        actualInFlight = 0

        this.persistence = persistence
        this.callback = callback
        this.tokenStore = tokenStore
        this.clientComms = clientComms
        this.pingSender = pingSender
        this.highResolutionTimer = highResolutionTimer

        restoreState()
    }

    protected func setMaxInflight(maxInflight: Int64): Unit {
        this.maxInflight = maxInflight
        pendingMessages = SyncList<MqttWireMessage>(this.maxInflight)
    }

    protected func setKeepAlive(keepAliveSecs: Duration) {
        this.keepAliveNanos = keepAliveSecs
    }

    protected func getKeepAlive(): Duration {
        return keepAliveNanos
    }

    protected func setCleanSession(cleanSession: Bool): Unit {
        this.cleanSession = cleanSession
    }

    protected func getCleanSession(): Bool {
        return this.cleanSession
    }

    private func getSendPersistenceKey(message: MqttWireMessage): String {
        return "${PERSISTENCE_SENT_PREFIX}${message.getMessageId()}"
    }

    private func getSendPersistenceKey(messageId: Int64): String {
        return "${PERSISTENCE_SENT_PREFIX}${messageId}"
    }

    private func getSendConfirmPersistenceKey(message: MqttWireMessage): String {
        return "${PERSISTENCE_CONFIRMED_PREFIX}${message.getMessageId()}"
    }

    private func getReceivedPersistenceKey(message: MqttWireMessage): String {
        return "${PERSISTENCE_RECEIVED_PREFIX}${message.getMessageId()}"
    }

    private func getReceivedPersistenceKey(messageId: Int64): String {
        return "${PERSISTENCE_RECEIVED_PREFIX}${messageId}"
    }

    private func getSendBufferedPersistenceKey(message: MqttWireMessage): String {
        return "${PERSISTENCE_SENT_BUFFERED_PREFIX}${ message.getMessageId()}"
    }

    protected func clearState() {
        let methodName: String = "clearState"
        // @TRACE 603=clearState
        log.trace(CLASS_NAME, methodName, ">")

        persistence.clear()
        inUseMsgIds = ConcurrentHashMap<Int64, Int64>()
        pendingMessages.clear()
        pendingFlows.clear()
        outboundQoS2 = ConcurrentHashMap<Int64, MqttWireMessage>()
        outboundQoS1 = ConcurrentHashMap<Int64, MqttWireMessage>()
        outboundQoS0 = ConcurrentHashMap<Int64, MqttWireMessage>()
        inboundQoS2 = ConcurrentHashMap<Int64, MqttWireMessage>()
        tokenStore.clear()
    }

    private func restoreMessage(key: String, persistable: MqttPersistable): MqttWireMessage {
        let methodName: String = "restoreMessage"
        let message: MqttWireMessage
        try {
            message = MqttWireMessage.createWireMessage(persistable)
        } catch (ex: MqttException) {
            // @TRACE 602=key={0} exception
            log.trace(CLASS_NAME, methodName, "602", [key], ex)
            if (ex.getCause().getOrThrow() is IllegalStateException) {
                // Premature end-of-file means that the message is corrupted
                if (!key.isEmpty()) {
                    persistence.remove(key)
                }
            }
            throw ex
        }
        // @TRACE 601=key={0} message={1}
        log.trace(CLASS_NAME, methodName, "601", [key])
        return message
    }

    private func insertInOrder(list: SyncList<MqttWireMessage>, newMsg: MqttWireMessage): Unit {
        var newMsgId: Int64 = newMsg.getMessageId()
        var i: Int64 = 0
        while (i < list.size) {
            var otherMsg: MqttWireMessage = list.get(i).getOrThrow()
            var otherMsgId: Int64 = otherMsg.getMessageId()
            if (otherMsgId > newMsgId) {
                list.insert(i, newMsg)
                return
            }
            i++
        }
        list.append(newMsg)
    }

    private func reOrder(list: SyncList<MqttWireMessage>): SyncList<MqttWireMessage> {

        // here up the new list
        var newList: SyncList<MqttWireMessage> = SyncList<MqttWireMessage>()

        if (list.size == 0) {
            return newList // nothing to reorder
        }

        var previousMsgId: Int64 = 0
        var largestGap: Int64 = 0
        var largestGapMsgIdPosInList: Int64 = 0
        var i: Int64 = 0
        while (i < list.size) {
            var currentMsgId: Int64 = list.get(i).getOrThrow().getMessageId()
            if (currentMsgId - previousMsgId > largestGap) {
                largestGap = currentMsgId - previousMsgId
                largestGapMsgIdPosInList = i
                i++
            }
            previousMsgId = currentMsgId
            i++
        }
        var lowestMsgId: Int64 = list.get(0).getOrThrow().getMessageId()
        var highestMsgId: Int64 = previousMsgId // last in the sorted list

        // we need to check that the gap after highest msg id to the lowest msg id is not beaten
        if (MAX_MSG_ID - highestMsgId + lowestMsgId > largestGap) {
            largestGapMsgIdPosInList = 0
        }

        // starting message has been located, let's start from this point on
        i = largestGapMsgIdPosInList
        while (i < list.size) {
            newList.append(list.get(i).getOrThrow())
            i++
        }

        // and any wrapping back to the beginning
        i = 0

        while (i < largestGapMsgIdPosInList) {
            newList.append(list.get(i).getOrThrow())
            i++
        }

        return newList
    }

    protected func restoreState(): Unit {
        var methodName: String = "restoreState"
        var messageKeys: Iterator<String> = persistence.keys()
        var persistable: MqttPersistable
        var key: String
        var highestMsgId: Int64 = nextMsgId
        var orphanedPubRels: SyncList<String> = SyncList<String>()
        // @TRACE 600=>
        log.trace(CLASS_NAME, methodName, "600")

        for (i in messageKeys) {
            key = i
            persistable = persistence.get(key)
            var message: MqttWireMessage = restoreMessage(key, persistable)
            if (key.startsWith(PERSISTENCE_RECEIVED_PREFIX)) {
                // @TRACE 604=inbound QoS 2 publish key={0} message={1}
                log.trace(CLASS_NAME, methodName, "604", [key, message])

                // The inbound messages that we have persisted will be QoS 2 
                inboundQoS2.put(message.getMessageId(), message)
            } else if (key.startsWith(PERSISTENCE_SENT_PREFIX)) {
                var sendMessage: MqttPublish = (message as MqttPublish).getOrThrow()
                highestMsgId = max(sendMessage.getMessageId(), highestMsgId)
                if (persistence.containsKey(getSendConfirmPersistenceKey(sendMessage))) {
                    var persistedConfirm: MqttPersistable = persistence.get(getSendConfirmPersistenceKey(sendMessage))
                    // QoS 2, and CONFIRM has already been sent...
                    // NO DUP flag is allowed for 3.1.1 spec while it's not clear for 3.1 spec
                    // So we just remove DUP
                    var confirmMessage: ?MqttPubRel = restoreMessage(key, persistedConfirm) as MqttPubRel
                    if (confirmMessage.isSome()) {
                        confirmMessage.getOrThrow().setDuplicate(true) // REMOVED
                        // @TRACE 605=outbound QoS 2 pubrel key={0} message={1}
                        log.trace(CLASS_NAME, methodName, "605", [key, message])

                        outboundQoS2.put(confirmMessage.getOrThrow().getMessageId(), confirmMessage.getOrThrow())
                    } else {
                        // @TRACE 606=outbound QoS 2 completed key={0} message={1}
                        log.trace(CLASS_NAME, methodName, "606", [key, message])
                    }
                } else {
                    // QoS 1 or 2, with no CONFIRM sent...
                    // Put the SEND to the list of pending messages, ensuring message ID ordering...
                    sendMessage.setDuplicate(true)
                    if (sendMessage.getMessage().getQos() == 2) {
                        // @TRACE 607=outbound QoS 2 publish key={0} message={1}
                        log.trace(CLASS_NAME, methodName, "607", [key, message])

                        outboundQoS2.put(sendMessage.getMessageId(), sendMessage)
                    } else {
                        // @TRACE 608=outbound QoS 1 publish key={0} message={1}
                        log.trace(CLASS_NAME, methodName, "608", [key, message])

                        outboundQoS1.put(sendMessage.getMessageId(), sendMessage)
                    }
                }
                let tok: MqttDeliveryToken = tokenStore.restoreToken(sendMessage)
                //tok.internalTok.setClient(clientComms.getClient())
                inUseMsgIds.put(sendMessage.getMessageId(), sendMessage.getMessageId())
            } else if (key.startsWith(PERSISTENCE_SENT_BUFFERED_PREFIX)) {

                // Buffered outgoing messages that have not yet been sent at all
                var sendMessage: MqttPublish = (message as MqttPublish).getOrThrow()
                highestMsgId = max(sendMessage.getMessageId(), highestMsgId)
                if (sendMessage.getMessage().getQos() == 2) {
                    // @TRACE 607=outbound QoS 2 publish key={0} message={1}
                    log.trace(CLASS_NAME, methodName, "607", [key, message])
                    outboundQoS2.put(sendMessage.getMessageId(), sendMessage)
                } else if (sendMessage.getMessage().getQos() == 1) {
                    // @TRACE 608=outbound QoS 1 publish key={0} message={1}
                    log.trace(CLASS_NAME, methodName, "608", [key, message])

                    outboundQoS1.put(sendMessage.getMessageId(), sendMessage)
                } else {
                    // @TRACE 511=outbound QoS 0 publish key={0} message={1}
                    log.trace(CLASS_NAME, methodName, "511", [key, message])
                    outboundQoS0.put(sendMessage.getMessageId(), sendMessage)
                    // Because there is no Puback, we have to trust that this is enough to send the message
                    persistence.remove(key)
                }

                let tok: MqttDeliveryToken = tokenStore.restoreToken(sendMessage)
                //tok.internalTok.setClient(clientComms.getClient())
                inUseMsgIds.put(sendMessage.getMessageId(), sendMessage.getMessageId())
            } else if (key.startsWith(PERSISTENCE_CONFIRMED_PREFIX)) {
                var pubRelMessage: MqttPubRel = (message as MqttPubRel).getOrThrow()
                if (!persistence.containsKey(getSendPersistenceKey(pubRelMessage))) {
                    orphanedPubRels.append(key)
                }
            }
        }

        messageKeys = orphanedPubRels.iterator()
        for (i in messageKeys) {
            key = i
            // @TRACE 609=removing orphaned pubrel key={0}
            log.trace(CLASS_NAME, methodName, "609", [key])

            persistence.remove(key)
        }

        nextMsgId = highestMsgId
    }

    private func restoreInflightMessages(): Unit {
        let methodName: String = "restoreInflightMessages"
        var pendingMessages = SyncList<MqttWireMessage>(this.maxInflight)
        var pendingFlows = SyncList<MqttWireMessage>()

        for ((key, value) in outboundQoS2) {
            var msg = value
            if (msg is MqttPublish) {
                // @TRACE 610=QoS 2 publish key={0}
                log.trace(CLASS_NAME, methodName, "610", [key])
                // set DUP flag only for PUBLISH, but NOT for PUBREL (spec 3.1.1)
                msg.setDuplicate(true)
                insertInOrder(pendingMessages, (msg as MqttPublish).getOrThrow())
            } else if (msg is MqttPubRel) {
                // @TRACE 611=QoS 2 pubrel key={0}
                log.trace(CLASS_NAME, methodName, "611", [key])

                insertInOrder(pendingFlows, (msg as MqttPubRel).getOrThrow())
            }
        }
        for ((key, _) in outboundQoS1) {
            var msg: MqttPublish = (outboundQoS1.get(key) as MqttPublish).getOrThrow()
            msg.setDuplicate(true)
            // @TRACE 612=QoS 1 publish key={0}
            log.trace(CLASS_NAME, methodName, "612", [key])

            insertInOrder(pendingMessages, msg)
        }
        for ((key, _) in outboundQoS0) {
            var msg: MqttPublish = (outboundQoS0.get(key) as MqttPublish).getOrThrow()
            // @TRACE 512=QoS 0 publish key={0}
            log.trace(CLASS_NAME, methodName, "512", [key])
            insertInOrder(pendingMessages, msg)
        }

        this.pendingFlows = reOrder(pendingFlows)
        this.pendingMessages = reOrder(pendingMessages)
    }

    public func send(message: MqttWireMessage, token: ?MqttToken): Unit {
        let methodName: String = "send"
        if (message.isMessageIdRequired() && (message.getMessageId() == 0)) {
            if (message is MqttPublish && (((message as MqttPublish).getOrThrow()).getMessage().getQos() != 0)) {
                message.setMessageId(getNextMessageId())
            } else if (message is MqttPubAck || message is MqttPubRec || message is MqttPubRel || message is MqttPubComp ||
                message is MqttSubscribe || message is MqttSuback || message is MqttUnsubscribe ||
                message is MqttUnsubAck) {
                message.setMessageId(getNextMessageId())
            }
        }
        if (token.isSome()) {
            message.setToken(token())
            try {
                token?.internalTok.setMessageID(message.getMessageId())
            } catch (e: Exception) {}
        }

        if (message is MqttPublish) {
            synchronized(queueLock) {
                if (actualInFlight >= this.maxInflight) {
                    // @TRACE 613= sending {0} msgs at max inflight window
                    log.trace(CLASS_NAME, methodName, "613", [actualInFlight])

                    throw MqttException(MqttException.REASON_CODE_MAX_INFLIGHT)
                }

                var innerMessage: MqttMessage = (message as MqttPublish).getOrThrow().getMessage()
                // @TRACE 628=pending publish key={0} qos={1} message={2}
                log.trace(CLASS_NAME, methodName, "628", [message.getMessageId(), innerMessage.getQos(), message])

                match (innerMessage.getQos()) {
                    case 2 =>
                        outboundQoS2.put(message.getMessageId(), message)
                        persistence.put(getSendPersistenceKey(message), (message as MqttPublish).getOrThrow())
                        tokenStore.saveToken(token(), message)
                    case 1 =>
                        outboundQoS1.put(message.getMessageId(), message)
                        persistence.put(getSendPersistenceKey(message), (message as MqttPublish).getOrThrow())
                        tokenStore.saveToken(token(), message)
                    case 0 => tokenStore.saveToken(token(), message)
                    case _ => ()
                }
                pendingMessages.append(message)
                queueLock.notifyAll()
            }
        } else {
            // @TRACE 615=pending send key={0} message {1}
            log.trace(CLASS_NAME, methodName, "615", [message.getMessageId()])

            if (message is MqttConnect) {
                synchronized(queueLock) {
                    // Add the connect action at the head of the pending queue ensuring it jumps
                    // ahead of any of other pending actions.
                    tokenStore.saveToken(token(), message)
                    pendingFlows.insert(0, message)
                    queueLock.notifyAll()
                }
            } else {
                if (message is MqttPingReq) {
                    this.pingCommand = message
                } else if (message is MqttPubRel) {
                    outboundQoS2.put(message.getMessageId(), message)
                    persistence.put(getSendConfirmPersistenceKey(message), (message as MqttPubRel).getOrThrow())
                } else if (message is MqttPubComp) {
                    persistence.remove(getReceivedPersistenceKey(message))
                }

                synchronized(queueLock) {
                    if (!(message is MqttAck)) {
                        tokenStore.saveToken(token(), message)
                    }
                    pendingFlows.append(message)
                    queueLock.notifyAll()
                }
            }
        }
    }

    public func persistBufferedMessage(message: MqttWireMessage): Unit {
        let methodName: String = "persistBufferedMessage"
        var key: String = getSendBufferedPersistenceKey(message)

        // Because the client will have disconnected, we will want to re-open persistence
        try {
            message.setMessageId(getNextMessageId())
            key = getSendBufferedPersistenceKey(message)
            try {
                persistence.put(key, (message as MqttPublish).getOrThrow())
            } catch (mpe: MqttPersistenceException) {
                // @TRACE 515=Could not Persist, attempting to Re-Open Persistence Store
                log.trace(CLASS_NAME, methodName, "515")
                persistence.open("this.clientComms.getClient().getClientId()", "this.clientComms.getClient().getServerURI()"
                )
                persistence.put(key, (message as MqttPublish).getOrThrow())
            }
            // @TRACE 513=Persisted Buffered Message key={0}
            log.trace(CLASS_NAME, methodName, "513", [key])
        } catch (ex: MqttException) {
            // @TRACE 514=Failed to persist buffered message key={0}
            log.warn(CLASS_NAME, methodName, "514", [key])
            throw ex
        }
    }

    public func unPersistBufferedMessage(message: MqttWireMessage): Unit {
        let methodName: String = "unPersistBufferedMessage"
        try {
            // @TRACE 517=Un-Persisting Buffered message key={0}
            log.trace(CLASS_NAME, methodName, "517", [message.getKey()])
            persistence.remove(getSendBufferedPersistenceKey(message))
        } catch (mpe: MqttPersistenceException) {
            // @TRACE 518=Failed to Un-Persist Buffered message key={0}
            log.trace(CLASS_NAME, methodName, "518", [message.getKey()])
        }
    }

    protected func undo(message: MqttPublish): Unit {
        let methodName: String = "undo"
        synchronized(queueLock) {
            // @TRACE 618=key={0} QoS={1} 
            log.trace(CLASS_NAME, methodName, "618", [message.getMessageId(), message.getMessage().getQos()])

            if (message.getMessage().getQos() == 1) {
                outboundQoS1.remove(message.getMessageId())
            } else {
                outboundQoS2.remove(message.getMessageId())
            }
            pendingMessages.removeIf({v: MqttWireMessage => return (refEq(v, message))})

            persistence.remove(getSendPersistenceKey(message))
            tokenStore.removeToken(message)
            if (message.getMessage().getQos() > 0) {
                // Free this message Id so it can be used again
                releaseMessageId(message.getMessageId())
                // Set the messageId to 0 so if it's ever retried, it will get a new messageId
                message.setMessageId(0)
            }

            checkQuiesceLock()
        }
    }

    protected func removeMessage(token: IMqttDeliveryToken): Bool {
        let message: MqttMessage = token.getMessage().getOrThrow()
        var messageId: Int64 = token.getMessageId()
        var result: Bool = false
        synchronized(queueLock) {
            if (message.getQos() == 1) {
                if (outboundQoS1.remove(messageId).isSome()) {
                    result = true
                }
            }
            if (message.getQos() == 2) {
                if (outboundQoS2.remove(messageId).isSome()) {
                    result = true
                }
            }
            var size = pendingMessages.size
            pendingMessages.removeIf({v: MqttWireMessage => return (refEq(v, message))})
            if (pendingMessages.size < size) {
                result = true
            }
            persistence.remove(getSendPersistenceKey(messageId))
            var key: String = "${messageId}"
            tokenStore.removeToken(key)
            releaseMessageId(messageId)
            decrementInFlight()
        }
        return result
    }

    public func checkForActivity(pingCallback: ?IMqttActionListener): ?MqttToken {
        let methodName: String = "checkForActivity"
        // @TRACE 616=checkForActivity entered
        log.trace(CLASS_NAME, methodName, "616")

        synchronized(quiesceLock) {
            // No ping while quiescing
            if (quiescing) {
                return None
            }
        }

        var token: ?MqttToken = None
        var nextPingTime: Duration = this.keepAliveNanos // milliseconds relative time

        if (connected_p && this.keepAliveNanos.toNanoseconds() > 0) {
            var time: Duration = highResolutionTimer.duration()
            // Below might not be necessary since move to nanoTime (Issue #278)
            // Reduce schedule frequency since System.currentTimeMillis is no accurate, add a buffer
            // It is 1/10 in minimum keepalive unit.
            var delta: Duration = Duration.nanosecond * 100000

            synchronized(pingOutstandingLock) {

                // Is the broker connection lost because the broker did not reply to my ping?                                                                                                                                 
                if (pingOutstanding > 0 && (time - lastInboundActivity >= keepAliveNanos + delta)) {
                    // lastInboundActivity will be updated once receiving is done.                                                                                                                                        
                    // Add a delta, since the timer and System.currentTimeMillis() is not accurate.     
                    // A ping is outstanding but no packet has been received in KA so connection is deemed broken                                                                                                         
                    // @TRACE 619=Timed out as no activity, keepAlive={0} lastOutboundActivity={1} lastInboundActivity={2} time={3} lastPing={4}                                                                           
                    log.info(
                        CLASS_NAME,
                        methodName,
                        "619",
                        [this.keepAliveNanos, lastOutboundActivity, lastInboundActivity, time, lastPing]
                    )

                    // A ping has already been sent. At this point, assume that the                                                                                                                                       
                    // broker has hung and the TCP layer hasn't noticed.                                                                                                                                                  
                    throw ExceptionHelper.createMqttException(MqttException.REASON_CODE_CLIENT_TIMEOUT)
                }

                // Is the broker connection lost because I could not get any successful write for 2 keepAlive intervals?                                                                                                      
                if (pingOutstanding == 0 && (time - lastOutboundActivity >= keepAliveNanos * 2)) {

                    // I am probably blocked on a write operations as I should have been able to write at least a ping message                                                                                                    
                    log.info(
                        CLASS_NAME,
                        methodName,
                        "642",
                        [this.keepAliveNanos, lastOutboundActivity, lastInboundActivity, time, lastPing]
                    )

                    // A ping has not been sent but I am not progressing on the current write operation. 
                    // At this point, assume that the broker has hung and the TCP layer hasn't noticed.                                                                                                                                                  
                    throw ExceptionHelper.createMqttException(MqttException.REASON_CODE_WRITE_TIMEOUT)
                }

                // 1. Is a ping required by the client to verify whether the broker is down?                                                                                                                                  
                //    Condition: ((pingOutstanding == 0 && (time - lastInboundActivity >= keepAlive + delta)))                                                                                                                
                //    In this case only one ping is sent. If not confirmed, client will assume a lost connection to the broker.                                                                                               
                // 2. Is a ping required by the broker to keep the client alive?                                                                                                                                              
                //    Condition: (time - lastOutboundActivity >= keepAlive - delta)                                                                                                                                           
                //    In this case more than one ping outstanding may be necessary.                                                                                                                                           
                //    This would be the case when receiving a large message                                                                                                                                                  
                //    the broker needs to keep receiving a regular ping even if the ping response are queued after the long message                                                                                           
                //    If lacking to do so, the broker will consider my connection lost and cut my socket.                                                                                                                     
                if ((pingOutstanding == 0 && (time - lastInboundActivity >= keepAliveNanos - delta)) || (time -
                    lastOutboundActivity >= keepAliveNanos - delta)) {

                    // @TRACE 620=ping needed. keepAlive={0} lastOutboundActivity={1} lastInboundActivity={2}                                                                                                              
                    log.trace(
                        CLASS_NAME,
                        methodName,
                        "620",
                        [this.keepAliveNanos, lastOutboundActivity, lastInboundActivity]
                    )

                    //token = MqttToken(clientComms.getClient().getClientId())
                    if (pingCallback.isSome()) {
                        token.getOrThrow().setActionCallback(pingCallback.getOrThrow())
                    }
                    tokenStore.saveToken(token.getOrThrow(), pingCommand)
                    pendingFlows.insert(0, pingCommand)

                    nextPingTime = getKeepAlive()

                    // Wake sender thread since it may be in wait state (in ClientState.get())                                                                                                                             
                    notifyQueueLock()
                } else {
                    // @TRACE 634=ping not needed yet. Schedule next ping.
                    log.trace(CLASS_NAME, methodName, "634", None)
                    var elapsedSinceLastActivityNanos: Duration = time - lastOutboundActivity
                    var elapsedSinceLastActivityMillis: Duration = elapsedSinceLastActivityNanos
                    nextPingTime = Duration.nanosecond * max(
                        1,
                        (getKeepAlive() - elapsedSinceLastActivityMillis).toNanoseconds()
                    )
                }
            }
            // @TRACE 624=Schedule next ping at {0}                                                                                                                                                                                
            log.trace(CLASS_NAME, methodName, "624", [nextPingTime])
            pingSender.schedule(nextPingTime)
        }

        return token
    }

    protected func get(): ?MqttWireMessage {
        let methodName: String = "get"
        var result: ?MqttWireMessage = None

        synchronized(queueLock) {
            while (result.isNone()) {

                // If there is no work wait until there is work.
                // If the inflight window is full and no flows are pending wait until space is freed.
                // In both cases queueLock will be notified.
                if ((pendingMessages.isEmpty() && pendingFlows.isEmpty()) || (pendingFlows.isEmpty() &&
                    actualInFlight >= this.maxInflight)) {
                    try {
                        // @TRACE 644=wait for new work or for space in the inflight window 
                        log.trace(CLASS_NAME, methodName, "644")

                        queueLock.wait()

                        // @TRACE 647=new work or ping arrived 
                        log.trace(CLASS_NAME, methodName, "647")
                    } catch (e: IllegalSynchronizationStateException) {
                    }
                }

                // Handle the case where not connected. This should only be the case if: 
                // - in the process of disconnecting / shutting down
                // - in the process of connecting
                if ((!connected_p && (pendingFlows.isEmpty() || !(pendingFlows.get(0).getOrThrow() is MqttConnect)))) {
                    // @TRACE 621=no outstanding flows and not connected
                    log.trace(CLASS_NAME, methodName, "621")

                    return None
                }

                // Check if there is a need to send a ping to keep the session alive. 
                // Note this check is done before processing messages. If not done first
                // an app that only publishes QoS 0 messages will prevent keepalive processing
                // from functioning. 
                // Use pinger, don't check here			
                // Now process any queued flows or messages
                if (!pendingFlows.isEmpty()) {
                    // Process the first "flow" in the queue
                    result = pendingFlows.remove(0)
                    if (result.getOrThrow() is MqttPubRel) {
                        inFlightPubRels++

                        // @TRACE 617=+1 inflightpubrels={0}
                        log.trace(CLASS_NAME, methodName, "617", [inFlightPubRels])
                    }

                    checkQuiesceLock()
                } else if (!pendingMessages.isEmpty()) {

                    // If the inflight window is full then messages are not 
                    // processed until the inflight window has space. 
                    if (actualInFlight < this.maxInflight) {
                        // The in flight window is not full so process the 
                        // first message in the queue
                        result = pendingMessages.get(0).getOrThrow()
                        pendingMessages.remove(0)
                        actualInFlight++

                        // @TRACE 623=+1 actualInFlight={0}
                        log.trace(CLASS_NAME, methodName, "623", [actualInFlight])
                    } else {
                        // @TRACE 622=inflight window full
                        log.trace(CLASS_NAME, methodName, "622")
                    }
                }
            }
        }
        return result
    }

    public func setKeepAliveInterval(interval: Duration): Unit {
        this.keepAliveNanos = interval
    }

    public func notifySentBytes(sentBytesCount: Int64): Unit {
        let methodName: String = "notifySentBytes"
        if (sentBytesCount > 0) {
            this.lastOutboundActivity = highResolutionTimer.duration()
        }
        // @TRACE 643=sent bytes count={0}                                                                                                                                                                                            
        log.trace(CLASS_NAME, methodName, "643", [sentBytesCount])
    }

    protected func notifySent(message: MqttWireMessage) {
        let methodName: String = "notifySent"

        this.lastOutboundActivity = highResolutionTimer.duration()
        // @TRACE 625=key={0}
        log.trace(CLASS_NAME, methodName, "625", [message.getKey()])

        let token: MqttToken = if (let Some(v) <- message.getToken()) {
            v
        } else if (let Some(v) <- tokenStore.getToken(message)) {
            v
        } else {
            return
        }
        token.internalTok.notifySent()
        if (message is MqttPingReq) {
            synchronized(pingOutstandingLock) {
                var time: Duration = highResolutionTimer.duration()
                synchronized(pingOutstandingLock) {
                    lastPing = time
                    pingOutstanding++
                }
                // @TRACE 635=ping sent. pingOutstanding: {0}                                                                                                                                                                  
                log.trace(CLASS_NAME, methodName, "635", [pingOutstanding])
            }
        } else if (message is MqttPublish) {
            if (((message as MqttPublish).getOrThrow()).getMessage().getQos() == 0) {
                // once a QoS 0 message is sent we can clean up its records straight away as
                // we won't be hearing about it again
                token.internalTok.markComplete(None, None)
                callback?.asyncOperationComplete(token)
                decrementInFlight()
                releaseMessageId(message.getMessageId())
                tokenStore.removeToken(message)
                checkQuiesceLock()
            }
        }
    }

    private func decrementInFlight(): Unit {
        let methodName: String = "decrementInFlight"
        synchronized(queueLock) {
            actualInFlight--
            // @TRACE 646=-1 actualInFlight={0}
            log.trace(CLASS_NAME, methodName, "646", [actualInFlight])

            if (!checkQuiesceLock()) {
                queueLock.notifyAll()
            }
        }
    }

    protected func checkQuiesceLock(): Bool {
        let methodName: String = "checkQuiesceLock"
        var tokC: Int64 = tokenStore.count()
        if (quiescing && tokC == 0 && pendingFlows.size == 0 && callback.getOrThrow().isQuiesced()) {
            // @TRACE 626=quiescing={0} actualInFlight={1} pendingFlows={2} inFlightPubRels={3} callbackQuiesce={4} tokens={5}
            log.trace(
                CLASS_NAME,
                methodName,
                "626",
                [quiescing, actualInFlight, pendingFlows.size, inFlightPubRels, callback.getOrThrow().isQuiesced(), tokC]
            )
            synchronized(quiesceLock) {
                quiesceLock.notifyAll()
            }
            return true
        }
        return false
    }

    public func notifyReceivedBytes(receivedBytesCount: Int64): Unit {
        let methodName: String = "notifyReceivedBytes"
        if (receivedBytesCount > 0) {
            this.lastInboundActivity = highResolutionTimer.duration()
        }
        // @TRACE 630=received bytes count={0}                                                                                                                                                                                        
        log.trace(CLASS_NAME, methodName, "630", [receivedBytesCount])
    }

    protected func notifyReceivedAck(ack: MqttAck): Unit {
        let methodName: String = "notifyReceivedAck"
        this.lastInboundActivity = highResolutionTimer.duration()

        // @TRACE 627=received key={0} message={1}
        log.trace(CLASS_NAME, methodName, "627", [ack.getMessageId(), ack])

        var token: ?MqttToken = tokenStore.getToken(ack)
        var mex: ?MqttException = None

        if (token.isNone()) {
            // @TRACE 662=no message found for ack id={0}
            log.trace(CLASS_NAME, methodName, "662", [ack.getMessageId()])
        } else if (ack is MqttPubRec) {
            // Complete the QoS 2 flow. Unlike all other
            // flows, QoS is a 2 phase flow. The second phase sends a
            // PUBREL - the operation is not complete until a PUBCOMP
            // is received
            var rel: MqttPubRel = MqttPubRel((ack as MqttPubRec).getOrThrow())
            this.send(rel, token)
        } else if (ack is MqttPubAck || ack is MqttPubComp) {
            // QoS 1 & 2 notify users of result before removing from
            // persistence
            notifyResult(ack, token.getOrThrow(), mex)
            // Do not remove publish / delivery token at this stage
            // do this when the persistence is removed later 
        } else if (ack is MqttPingResp) {
            synchronized(pingOutstandingLock) {
                pingOutstanding = max(0, pingOutstanding - 1)
                notifyResult(ack, token.getOrThrow(), mex)
                if (pingOutstanding == 0) {
                    tokenStore.removeToken(ack)
                }
            }
            // @TRACE 636=ping response received. pingOutstanding: {0}                                                                                                                                                     
            log.trace(CLASS_NAME, methodName, "636", [pingOutstanding])
        } else if (ack is MqttConnack) {
            var rc: Int64 = ((ack as MqttConnack).getOrThrow()).getReturnCode()
            if (rc == 0) {
                synchronized(queueLock) {
                    if (cleanSession) {
                        clearState()
                        // Add the connect token back in so that users can be  
                        // notified when connect completes.
                        tokenStore.saveToken(token(), ack)
                    }
                    inFlightPubRels = 0
                    actualInFlight = 0
                    restoreInflightMessages()
                    connected()
                }
            } else {
                mex = MqttException(rc)
                throw mex.getOrThrow()
            }

            clientComms.connectComplete((ack as MqttConnack).getOrThrow(), mex)
            notifyResult(ack, token.getOrThrow(), mex)
            tokenStore.removeToken(ack)

            // Notify the sender thread that there maybe work for it to do now
            synchronized(queueLock) {
                queueLock.notifyAll()
            }
        } else {
            notifyResult(ack, token.getOrThrow(), mex)
            releaseMessageId(ack.getMessageId())
            tokenStore.removeToken(ack)
        }

        checkQuiesceLock()
    }

    protected func notifyReceivedMsg(message: MqttWireMessage): Unit {
        let methodName: String = "notifyReceivedMsg"
        this.lastInboundActivity = highResolutionTimer.duration()

        // @TRACE 651=received key={0} message={1}
        log.trace(CLASS_NAME, methodName, "651", [message.getMessageId(), message])

        if (!quiescing) {
            if (message is MqttPublish) {
                var send: MqttPublish = (message as MqttPublish).getOrThrow()
                match (send.getMessage().getQos()) {
                    case 0 => if (callback.isSome()) {
                        callback.getOrThrow().messageArrived(send)
                    }
                    case 1 => if (callback.isSome()) {
                        callback.getOrThrow().messageArrived(send)
                    }
                    case 2 =>
                        persistence.put(
                            getReceivedPersistenceKey(message),
                            (message as MqttPublish).getOrThrow()
                        )
                        inboundQoS2.put(send.getMessageId(), send)
                        this.send(MqttPubRec(send), None)
                    case _ => () // should NOT reach here
                }
            } else if (message is MqttPubRel) {
                var sendMsg = inboundQoS2.get(message.getMessageId())
                if (sendMsg.isSome()) {
                    if (callback.isSome()) {
                        callback.getOrThrow().messageArrived((sendMsg.getOrThrow() as MqttPublish).getOrThrow())
                    }
                } else {
                    // Original publish has already been delivered.
                    var pubComp: MqttPubComp = MqttPubComp(message.getMessageId())
                    this.send(pubComp, None)
                }
            }
        }
    }

    protected func notifyComplete(token: MqttToken): Unit {
        let methodName: String = "notifyComplete"

        let message: ?MqttWireMessage = token.internalTok.getWireMessage()

        if (message.isSome() && message.getOrThrow() is MqttAck) {
            var message = message.getOrThrow()

            // @TRACE 629=received key={0} token={1} message={2}
            log.trace(
                CLASS_NAME,
                methodName,
                "629",
                [message.getMessageId(), toString(token, objName: "MqttToken"), message]
            )

            var ack: MqttAck = (message as MqttAck).getOrThrow()

            if (ack is MqttPubAck) {

                // QoS 1 - user notified now remove from persistence...
                persistence.remove(getSendPersistenceKey(message))
                persistence.remove(getSendBufferedPersistenceKey(message))
                outboundQoS1.remove(ack.getMessageId())
                decrementInFlight()
                releaseMessageId(message.getMessageId())
                tokenStore.removeToken(message)
                // @TRACE 650=removed Qos 1 publish. key={0}
                log.trace(CLASS_NAME, methodName, "650", [ack.getMessageId()])
            } else if (ack is MqttPubComp) {
                // QoS 2 - user notified now remove from persistence...
                persistence.remove(getSendPersistenceKey(message))
                persistence.remove(getSendConfirmPersistenceKey(message))
                persistence.remove(getSendBufferedPersistenceKey(message))
                outboundQoS2.remove(ack.getMessageId())

                inFlightPubRels--
                decrementInFlight()
                releaseMessageId(message.getMessageId())
                tokenStore.removeToken(message)

                // @TRACE 645=removed QoS 2 publish/pubrel. key={0}, -1 inFlightPubRels={1}
                log.trace(CLASS_NAME, methodName, "645", [
                    ack.getMessageId(),
                    inFlightPubRels
                ])
            }

            checkQuiesceLock()
        }
    }

    protected func notifyResult(ack: MqttWireMessage, token: MqttToken, ex: ?MqttException): Unit {
        let methodName: String = "notifyResult"
        // unblock any threads waiting on the token  
        token.internalTok.markComplete(ack, ex)
        token.internalTok.notifyComplete()

        // Let the user know an async operation has completed and then remove the token
        if (ack is MqttAck && !(ack is MqttPubRec)) {
            // @TRACE 648=key{0}, msg={1}, excep={2}
            log.trace(CLASS_NAME, methodName, "648", [token.internalTok.getKey(), ack, ex])
            callback?.asyncOperationComplete(token)
        }
    }

    public func connected() {
        let methodName = "connected"
        // @TRACE 631=connected
        log.trace(CLASS_NAME, methodName, "631")
        this.connected_p = true

        pingSender.start() // Start ping thread when client connected to server.
    }

    public func resolveOldTokens(reason: ?MqttException): SyncList<MqttToken> {
        let methodName: String = "resolveOldTokens"
        // @TRACE 632=reason {0}
        log.trace(CLASS_NAME, methodName, "632", [reason])

        // If any outstanding let the user know the reason why it is still
        // outstanding by putting the reason shutdown is occurring into the 
        // token. 
        var shutReason: ?MqttException = reason
        if (reason.isNone()) {
            shutReason = MqttException(MqttException.REASON_CODE_CLIENT_DISCONNECTING)
        }

        // Set the token up so it is ready to be notified after disconnect
        // processing has completed. Do not 
        // remove the token from the store if it is a delivery token, it is 
        // valid after a reconnect. 
        var outT: SyncList<MqttToken> = tokenStore.getOutstandingTokens()
        for (tok in outT) {
            synchronized(lock) {
                tok
                if (!tok.isComplete() && !tok.internalTok.isCompletePending() && tok.getException().isNone()) {
                    tok.internalTok.setException(shutReason.getOrThrow())
                }
            }
            if (!(tok is MqttDeliveryToken)) {
                // If not a delivery token it is not valid on 
                // restart so remove
                tokenStore.removeToken(tok.internalTok.getKey().getOrThrow())
            }
        }
        return outT
    }

    public func disconnected(reason: ?MqttException) {
        let methodName: String = "disconnected"
        // @TRACE 633=disconnected
        log.trace(CLASS_NAME, methodName, "633", [reason])

        this.connected_p = false

        try {
            if (cleanSession) {
                clearState()
            }

            pendingMessages.clear()
            pendingFlows.clear()
            synchronized(pingOutstandingLock) {
                // Reset pingOutstanding to allow reconnects to assume no previous ping.
                pingOutstanding = 0
            }
        } catch (e: MqttException) {
            // Ignore as we have disconnected at this point
        }
    }

    private func releaseMessageId(msgId: Int64): Unit {
        synchronized(lock) {
            inUseMsgIds.remove(msgId)
        }
    }

    private func getNextMessageId(): Int64 {
        synchronized(lock) {
            var startingMessageId: Int64 = nextMsgId
            // Allow two complete passes of the message ID range. This gives
            // any asynchronous releases a chance to occur
            var loopCount: Int64 = 0
            do {
                nextMsgId++
                if (nextMsgId > MAX_MSG_ID) {
                    nextMsgId = MIN_MSG_ID
                }
                if (nextMsgId == startingMessageId) {
                    loopCount++
                    if (loopCount == 2) {
                        throw MqttException(MqttException.REASON_CODE_NO_MESSAGE_IDS_AVAILABLE)
                    }
                }
            } while (inUseMsgIds.contains(nextMsgId))
            var id: Int64 = nextMsgId
            inUseMsgIds.put(id, id)
            return nextMsgId
        }
    }

    public func quiesce(timeoutdur: Duration): Unit {
        let timeout = timeoutdur.toNanoseconds()
        let methodName: String = "quiesce"
        // If the timeout is greater than zero t
        if (timeout > 0) {
            // @TRACE 637=timeout={0}
            log.trace(CLASS_NAME, methodName, "637", [timeout])
            synchronized(queueLock) {
                this.quiescing = true
            }
            // We don't want to handle any new inbound messages
            callback?.quiesce()
            notifyQueueLock()

            synchronized(quiesceLock) {
                try {
                    // If token count is not zero there is outbound work to process and 
                    // if pending flows is not zero there is outstanding work to complete and
                    // if call back is not quiseced there it needs to complete. 
                    var tokc: Int64 = tokenStore.count()
                    if (tokc > 0 || pendingFlows.size > 0 || !callback.getOrThrow().isQuiesced()) {
                        // @TRACE 639=wait for outstanding: actualInFlight={0} pendingFlows={1} inFlightPubRels={2} tokens={3}
                        log.trace(CLASS_NAME, methodName, "639", [
                            actualInFlight,
                            pendingFlows.size,
                            inFlightPubRels,
                            tokc
                        ])

                        // wait for outstanding in flight messages to complete and
                        // any pending flows to complete
                        quiesceLock.wait(timeout: Duration.nanosecond * timeout)
                    }
                } catch (ex: IllegalSynchronizationStateException) {
                    // Don't care, as we're shutting down anyway
                }
            }

            // Quiesce time up or inflight messages delivered.  Ensure pending delivery
            // vectors are cleared ready for disconnect to be sent as the final flow.
            synchronized(queueLock) {
                if (!pendingMessages.isEmpty()) {
                    pendingMessages.clear()
                }
                if (!pendingFlows.isEmpty()) {
                    pendingFlows.clear()
                }
                quiescing = false
                actualInFlight = 0
            }
            // @TRACE 640=finished
            log.trace(CLASS_NAME, methodName, "640")
        }
    }

    public func notifyQueueLock(): Unit {
        let methodName: String = "notifyQueueLock"
        synchronized(queueLock) {
            // @TRACE 638=notifying queueLock holders
            log.trace(CLASS_NAME, methodName, "638")
            queueLock.notifyAll()
        }
    }

    protected func deliveryComplete(message: MqttPublish): Unit {
        let methodName: String = "deliveryComplete"

        // @TRACE 641=remove publish from persistence. key={0}
        log.trace(CLASS_NAME, methodName, "641", [message.getMessageId()])

        persistence.remove(getReceivedPersistenceKey(message))
        inboundQoS2.remove(message.getMessageId())
    }

    protected func deliveryComplete(messageId: Int64): Unit {
        let methodName: String = "deliveryComplete"

        // @TRACE 641=remove publish from persistence. key={0}
        log.trace(CLASS_NAME, methodName, "641", [messageId])

        persistence.remove(getReceivedPersistenceKey(messageId))
        inboundQoS2.remove(messageId)
    }

    public func getActualInFlight(): Int64 {
        return actualInFlight
    }

    public func getMaxInFlight(): Int64 {
        return maxInflight
    }

    protected func close(): Unit {
        inUseMsgIds = ConcurrentHashMap<Int64, Int64>()
        if (!pendingMessages.isEmpty()) {
            pendingMessages.clear()
        }
        pendingFlows.clear()
        outboundQoS2 = ConcurrentHashMap<Int64, MqttWireMessage>()
        outboundQoS1 = ConcurrentHashMap<Int64, MqttWireMessage>()
        outboundQoS0 = ConcurrentHashMap<Int64, MqttWireMessage>()
        inboundQoS2 = ConcurrentHashMap<Int64, MqttWireMessage>()
        tokenStore.clear()
        callback = None
        // clientComms = ClientComms()
    }
}
