package mqttv3

public class MessageCatalog {
    private static let LOOKUP: HashMap<Int, String> = HashMap(
        [
            (1, "Invalid protocol version"),
            (2, "Invalid client ID"),
            (3, "Broker unavailable"),
            (4, "Bad user name or password"),
            (5, "Not authorized to connect"),
            (6, "Unexpected error"),
            (119, "Invalid URI Provided that could not be used to create a NetworkModule: "),
            (32000, "Timed out waiting for a response from the server"),
            (32001, "Internal error, caused by no new message IDs being available"),
            (32002, "Timed out while waiting to write messages to the server"),
            (32100, "Client is connected"),
            (32101, "Client is disconnected"),
            (32102, "Client is currently disconnecting"),
            (32103, "Unable to connect to server"),
            (32104, "Client is not connected"),
            (32105, "The specified SocketFactory type does not match the broker URI"),
            (32106, "SSL configuration error"),
            (32107, "Disconnecting is not allowed from a callback method"),
            (32108, "Unrecognized packet"),
            (32109, "Connection lost"),
            (32110, "Connect already in progress"),
            (32111, "Client is closed"),
            (32200, "Persistence already in use"),
            (32201, "Token already in use"),
            (32202, "Too many publishes in progress")
        ]
    )
    public static func getMessage(id: Int): String {
        LOOKUP.get(id) ?? "MqttException"
    }
    protected func getLocalizedMessage(id: Int): String {
        LOOKUP.get(id) ?? "MqttException"
    }
}
