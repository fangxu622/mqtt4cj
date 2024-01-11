/*
 * @Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */
package mqttv3

/**
 * The NetworkModuleFactory provides a facility to discover and create {@link NetworkModule}s for URI schemes.
 */
public interface NetworkModuleFactory {
    /**
     * Returns all URI schemes that are supported by the NetworkModules created from this factory.
     *
     * @return an unmodifiable set of all supported URI schemes (lower case letters)
     */
    func getSupportedUriSchemes(): HashSet<String>

    /**
     * This method validates the {@link URI#getSchemeSpecificPart() scheme specific part} of all by this factory
     * supported URI schemes. If the provided URI does not fulfill the scheme requirements an
     * {@link IllegalArgumentException} must be thrown with explanatory a message.
     *
     * @param brokerUri to be validated
     * @throws IllegalArgumentException to signal an invalid URI the exception transports the cause
     */
    func validateURI(brokerUri: URL): Unit

    /**
     * Creates a NetworkModule instance.
     *
     * @param brokerUri used to connect to the broker
     * @param options   used for the connection
     * @param clientId  a client identifier that is unique on the server being connected to
     * @return a NetworkModule instance
     * @throws MqttException in case of any error during instance creation
     */
    func createNetworkModule(brokerUri: URL, options: MqttConnectOptions, clientId: String): NetworkModule
}

public class TCPNetworkModuleFactory <: NetworkModuleFactory {
    private var SupportedUriSchemes: ?HashSet<String> = None

    /**
     * Returns all URI schemes that are supported by the NetworkModules created from this factory.
     *
     * @return an unmodifiable set of all supported URI schemes (lower case letters)
     * @see URI#getScheme()
     */
    public func getSupportedUriSchemes(): HashSet<String> {
        if (SupportedUriSchemes.isNone()) {
            SupportedUriSchemes = HashSet<String>(["tcp"])
        }
        return SupportedUriSchemes()
    }

    /**
     * This method validates the {@link URI#getSchemeSpecificPart() scheme specific part} of all by this factory
     * supported URI schemes. If the provided URI does not fulfill the scheme requirements an
     * {@link IllegalArgumentException} must be thrown with explanatory a message.
     *
     * @param brokerUri to be validated
     * @throws IllegalArgumentException to signal an invalid URI; the exception transports the cause
     */
    public func validateURI(brokerUri: URL): Unit {
        if (brokerUri.path.size != 0) {
            throw IllegalArgumentException("URI path must be empty \"${brokerUri}\"")
        }
    }

    /**
     * Creates a NetworkModule instance.
     *
     * @param brokerUri used to connect to the broker
     * @param options used for the connection
     * @param clientId a client identifier that is unique on the server being connected to
     * @return a NetworkModule instance
     * @throws MqttException in case of any error during instance creation
     */
    public func createNetworkModule(brokerUri: URL, options: MqttConnectOptions, clientId: String): NetworkModule {
        if (brokerUri.path.size != 0) {
            throw IllegalArgumentException(brokerUri.toString())
        }
        let port: UInt16 = try {
            UInt16.parse(brokerUri.port)
        } catch (_) {
            1883
        }
        let url = brokerUri.replace(port: port.toString())

        let networkModule: TCPNetworkModule = TCPNetworkModule(
            url,
            clientId,
            factory: options.getSocketFactory() ?? DEFAULT_SOCKET_FACTORY,
            connTimeout: options.getConnectionTimeout()
        )

        return networkModule
    }
}

public class TLSNetworkModuleFactory <: NetworkModuleFactory {
    private var SupportedUriSchemes: ?HashSet<String> = None

    /**
     * Returns all URI schemes that are supported by the NetworkModules created from this factory.
     *
     * @return an unmodifiable set of all supported URI schemes (lower case letters)
     * @see URI#getScheme()
     */
    public func getSupportedUriSchemes(): HashSet<String> {
        if (SupportedUriSchemes.isNone()) {
            SupportedUriSchemes = HashSet<String>(["ssl"])
        }
        return SupportedUriSchemes()
    }

    /**
     * This method validates the {@link URI#getSchemeSpecificPart() scheme specific part} of all by this factory
     * supported URI schemes. If the provided URI does not fulfill the scheme requirements an
     * {@link IllegalArgumentException} must be thrown with explanatory a message.
     *
     * @param brokerUri to be validated
     * @throws IllegalArgumentException to signal an invalid URI; the exception transports the cause
     */
    public func validateURI(brokerUri: URL): Unit {
        if (brokerUri.path.size != 0) {
            throw IllegalArgumentException(brokerUri.toString())
        }
    }

    /**
     * Creates a NetworkModule instance.
     *
     * @param brokerUri used to connect to the broker
     * @param options used for the connection
     * @param clientId a client identifier that is unique on the server being connected to
     * @return a NetworkModule instance
     * @throws MqttException in case of any error during instance creation
     */
    public func createNetworkModule(brokerUri: URL, options: MqttConnectOptions, clientId: String): NetworkModule {
        if (brokerUri.path.size != 0) {
            throw IllegalArgumentException(brokerUri.path)
        }
        let port: UInt16 = try {
            UInt16.parse(brokerUri.port)
        } catch (_) {
            8883
        }
        let url = brokerUri.replace(port: port.toString())

        let netModule: TLSNetworkModule = TLSNetworkModule(
            url,
            clientId,
            factory: options.getSocketFactory() ?? DEFAULT_SOCKET_FACTORY,
            cfg: options.getTlsClientConfig() ?? DEFAULT_TLS_CLIENT_CONFIG,
            connTimeout: options.getConnectionTimeout()
        )

        return netModule
    }
}

public class WebSocketNetworkModuleFactory <: NetworkModuleFactory {
    private var SupportedUriSchemes: ?HashSet<String> = None

    /**
     * Returns all URI schemes that are supported by the NetworkModules created from this factory.
     *
     * @return an unmodifiable set of all supported URI schemes (lower case letters)
     * @see URI#getScheme()
     */
    public func getSupportedUriSchemes(): HashSet<String> {
        if (SupportedUriSchemes.isNone()) {
            SupportedUriSchemes = HashSet<String>(["ws"])
        }
        return SupportedUriSchemes()
    }

    /**
     * This method validates the {@link URI#getSchemeSpecificPart() scheme specific part} of all by this factory
     * supported URI schemes. If the provided URI does not fulfill the scheme requirements an
     * {@link IllegalArgumentException} must be thrown with explanatory a message.
     *
     * @param brokerUri to be validated
     * @throws IllegalArgumentException to signal an invalid URI; the exception transports the cause
     */
    public func validateURI(_: URL): Unit {
        // so specific requirements so far
    }

    /**
     * Creates a NetworkModule instance.
     *
     * @param brokerUri used to connect to the broker
     * @param options used for the connection
     * @param clientId a client identifier that is unique on the server being connected to
     * @return a NetworkModule instance
     * @throws MqttException in case of any error during instance creation
     */
    public func createNetworkModule(brokerUri: URL, options: MqttConnectOptions, clientId: String): NetworkModule {
        let port: UInt16 = try {
            UInt16.parse(brokerUri.port)
        } catch (_) {
            80
        }
        let url = brokerUri.replace(port: port.toString())
        var ws_path: String = "/mqtt"
        if (!url.rawPath.isEmpty()) {
            ws_path = url.rawPath
        }
        let ws_url = url.replace(path: ws_path)
        let netModule: WebSocketNetworkModule = WebSocketNetworkModule(
            ws_url,
            clientId,
            factory: options.getSocketFactory(),
            customWebsocketHeaders: options.getCustomWebSocketHeaders(),
            connTimeout: options.getConnectionTimeout()
        )
        // options.isSkipPortDuringHandshake()

        return netModule
    }
}

public class WebSocketSecureNetworkModuleFactory <: NetworkModuleFactory {
    private var SupportedUriSchemes: ?HashSet<String> = None

    /**
     * Returns all URI schemes that are supported by the NetworkModules created from this factory.
     *
     * @return an unmodifiable set of all supported URI schemes (lower case letters)
     * @see URI#getScheme()
     */
    public func getSupportedUriSchemes(): HashSet<String> {
        if (SupportedUriSchemes.isNone()) {
            SupportedUriSchemes = HashSet<String>(["wss"])
        }
        return SupportedUriSchemes()
    }

    /**
     * This method validates the {@link URI#getSchemeSpecificPart() scheme specific part} of all by this factory
     * supported URI schemes. If the provided URI does not fulfill the scheme requirements an
     * {@link IllegalArgumentException} must be thrown with explanatory a message.
     *
     * @param brokerUri to be validated
     * @throws IllegalArgumentException to signal an invalid URI; the exception transports the cause
     */
    public func validateURI(_: URL): Unit {
        // so specific requirements so far
    }

    /**
     * Creates a NetworkModule instance.
     *
     * @param brokerUri used to connect to the broker
     * @param options used for the connection
     * @param clientId a client identifier that is unique on the server being connected to
     * @return a NetworkModule instance
     * @throws MqttException in case of any error during instance creation
     */
    public func createNetworkModule(brokerUri: URL, options: MqttConnectOptions, clientId: String): NetworkModule {
        let port: UInt16 = try {
            UInt16.parse(brokerUri.port)
        } catch (_) {
            443
        }
        let url = brokerUri.replace(port: port.toString())
        var ws_path: String = "/mqtt"
        if (!url.rawPath.isEmpty()) {
            ws_path = url.rawPath
        }
        let ws_url = url.replace(path: ws_path)

        let netModule: WebSocketSecureNetworkModule = WebSocketSecureNetworkModule(
            ws_url,
            clientId,
            factory: options.getSocketFactory(),
            cfg: options.getTlsClientConfig() ?? DEFAULT_TLS_CLIENT_CONFIG,
            customWebsocketHeaders: options.getCustomWebSocketHeaders(),
            connTimeout: options.getConnectionTimeout()
        )
        // options.isSkipPortDuringHandshake()

        return netModule
    }
}

/**
 * The NetworkModuleService uses the installed NetworkModuleFactorys to create NetworkModule instances.
 * The selection of the appropriate NetworkModuleFactory is based on the URI scheme.
 */
public class NetworkModuleService {
    private static let FACTORY_SERVICE_LOADER: Array<NetworkModuleFactory> = [
        TCPNetworkModuleFactory(),
        TLSNetworkModuleFactory(),
        WebSocketNetworkModuleFactory(),
        WebSocketSecureNetworkModuleFactory()
    ]
    /**
     * Pattern to match URI authority parts: {@code authority = [userinfo"@"]host[":"port]}
     */
    private static let LOG: Logger = LoggerFactory.getLogger(MQTT_CLIENT_MSG_CAT, "NetworkModuleService")

    private init() {
        // no instances
    }

    /**
     * Validates the provided URI to be valid and that a NetworkModule is installed to serve it.
     *
     * @param brokerUri to be validated
     * @throws IllegalArgumentException is case the URI is invalid or there is no NetworkModule installed for the URI scheme
     */
    public static func validateURI(brokerUri: String): Unit {
        let uri: URL = try {
            URL.parse(brokerUri)
        } catch (e: Exception) {
            throw IllegalArgumentException("Can't parse string to URI \"${brokerUri}\"")
        }
        let scheme = uri.scheme.toAsciiLower()
        if (scheme.size == 0) {
            throw IllegalArgumentException("missing scheme in broker URI: ${brokerUri}")
        }
        for (factory in FACTORY_SERVICE_LOADER) {
            if (factory.getSupportedUriSchemes().contains(scheme)) {
                factory.validateURI(uri)
                return
            }
        }
        throw IllegalArgumentException("no NetworkModule installed for scheme \"${scheme}\" of URI \"${brokerUri}\"")
    }

    /**
     * Creates a NetworkModule instance for the provided address, using the given options.
     *
     * @param address  must be a valid URI
     * @param options  used to initialize the NetworkModule
     * @param clientId a client identifier that is unique on the server being connected to
     * @return a new NetworkModule instance
     * @throws MqttException            if the initialization fails
     * @throws IllegalArgumentException if the provided address is invalid
     */
    public static func createInstance(address: String, options: MqttConnectOptions, clientId: String): NetworkModule {
        try {
            let brokerUri: URL = URL.parse(address)
            let scheme = brokerUri.scheme.toAsciiLower()
            for (factory in FACTORY_SERVICE_LOADER) {
                if (factory.getSupportedUriSchemes().contains(scheme)) {
                    return factory.createNetworkModule(brokerUri, options, clientId)
                }
            }
            throw IllegalArgumentException(brokerUri.toString())
        } catch (e: Exception) {
            throw IllegalArgumentException(address)
        }
    }
}
