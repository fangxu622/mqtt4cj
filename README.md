<div align="center">
<h1>mqtt4cj</h1>
</div>

<p align="center">
<img alt="" src="https://img.shields.io/badge/release-v0.0.1-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/build-pass-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjc-v0.49.2-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjcov-90.2%25-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/project-open-brightgreen" style="display: inline-block;" />
</p>

## <img alt="" src="./doc/assets/readme-icon-introduction.png" style="display: inline-block;" width=3%/>介绍

MQTT（Message Queuing Telemetry Transport，消息队列遥测传输协议），是一种基于发布/订阅（publish/subscribe）模式的"轻量级"通讯协议，该协议构建于TCP/IP协议上。

### 特性

- 🚀 支持 tcp/tls/ws/wss 方式连接消息服务端
- 🚀 支持 mqttv3 协议连接消息服务端
- 🚀 支持 mqtt 主题订阅发布



## <img alt="" src="./doc/assets/readme-icon-framework.png" style="display: inline-block;" width=3%/> 架构

### 源码目录

```shell
.
├── README.md
├── doc
├── src
│   └── mqttv3
└── test   
    ├── HLT
    ├── LLT
    └── DOC
```

- `doc`存放库的设计文档、提案、库的使用文档
- `src`存放库源码目录
- `test/HLT`存放HLT用例
- `test/LLT`存放LLT用例
- `test/DOC`存放示例代码

### 接口说明

主要是核心类和成员函数说明,详情见 [API](./doc/feature_api.md)

## <img alt="" src="./doc/assets/readme-icon-compile.png" style="display: inline-block;" width=3%/> 使用说明

### 编译（win/linux）

```shell
cjpm build
```

### 接口说明
#### build

build(
    serverURI: String,
    clientId: String,
    persistence!: ?MqttClientPersistence = MqttDefaultFilePersistence(),
    pingSender!: MqttPingSender = TimerPingSender(),
    highResolutionTimer!: HighResolutionTimer = SystemHighResolutionTimer()
    ): MqttAsyncClient

创建 mqtt异步客户端

参数：

| 参数名              | 类型     | 必填      | 说明          |
|--------------------|----------|-----------|---------------|
| serverURI          | String   | 是        | 服务端URI地址  |
| clientId           | String   | 是        | 客户端id       |
| persistence        | String   | 否        | 持久化对象     |
| pingSender         | String   | 否        | pingSender对象 |
| highResolutionTimer| String   | 否        | 高精时间戳     |

返回值：
| 类型               | 说明                                    | 
|--------------------|----------------------------------------|
| MqttAsyncClient    | mqtt客户端，里面包括connect,publish等方法|

示例：
```typescript
        let client = MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", "clientId")
```

#### connect

public func connect(options: MqttConnectOptions, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

连接mqtt服务器

参数：

| 参数名              | 类型                | 必填      | 说明          |
|--------------------|---------------------|-----------|---------------|
| options            | MqttConnectOptions  | 是        | 连接配置对象   |
| userContext        | ?Any                | 否        | 用户上下文     |
| callback           | ?IMqttActionListener| 否        | 监听回调       |

返回值：
| 类型               | 说明              | 
|--------------------|------------------|
| IMqttToken         | IMqttToken接口对象|

示例：
```typescript
        var mqttClient: MqttAsyncClient = MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", "clientId")

        var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
        var duration = Duration.second * 30
        mqttConnectOptions.setKeepAliveInterval(duration)

        let connectToken = mqttClient.connect(mqttConnectOptions, None, None)
        connectToken.waitForCompletion()
        println(connectToken.isComplete()) // true
        println(connectToken.getMessageId()) // 0
```

#### publish
    public func publish(
        topic: String,
        payload: Array<Byte>,
        qos: Int64,
        retained: Bool,
        userContext: ?Any,
        callback: ?IMqttActionListener
    ): IMqttDeliveryToken

发布消息

参数：
| 参数名        | 类型                 | 必填      | 说明                        |
|---------------|---------------------|-----------|-----------------------------|
| topic         | String              | 是        | 发布主题                     |
| payload       | Array<Byte>         | 是        | 发布正文数组                 |
| qos           | Int64               | 是        | 要发布消息的服务质量（0、1或2）|
| retained      | Bool                | 是        | 消息是否应该被保留            |
| userContext   | ?Any                | 否        | 用户上下文                   |
| callback      | ?IMqttActionListener| 否        | 回调监听                     |

返回值：
| 类型               | 说明                  | 
|--------------------|----------------------|
| IMqttDeliveryToken | IMqttDeliveryToken对象|

示例：
```typescript
        var mqttClient: MqttAsyncClient = MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", "clientId")

        var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
        var duration = Duration.second * 30
        mqttConnectOptions.setKeepAliveInterval(duration)

        let connectToken = mqttClient.connect(mqttConnectOptions, None, None)
        connectToken.waitForCompletion()

        let pubToken: MqttDeliveryToken = mqttClient.publish("id_89_6361091", b"my data", 2, false, None, None)
        println(pubToken.isComplete()) // true
        println(pubToken.getMessageId()) // 1

        let disconnectToken = mqttClient.disconnect(None, None)
        disconnectToken.waitForCompletion()
```

#### subscribe
    public func subscribe(
        topicFilter: String,
        qos: Int64,
        userContext: ?Any,
        callback: ?IMqttActionListener,
        messageListener: ?IMqttMessageListener
    ): IMqttToken

订阅主题

参数：
| 参数名         | 类型                  | 必填      | 说明                        |
|----------------|----------------------|-----------|-----------------------------|
| topicFilter    | String               | 是        | 主题                         |
| qos            | Int64                | 是        | 要发布消息的服务质量（0、1或2）|
| userContext    | ?Any                 | 否        | 用户上下文                   |
| callback       | ?IMqttActionListener | 否        | 回调监听                     |
| messageListener| ?IMqttMessageListener| 否        | IMqttMessageListener对象     |

返回值：
| 类型               | 说明                  | 
|--------------------|----------------------|
| IMqttToken         | IMqttToken对象       |

示例：
```typescript
        var mqttClient: MqttAsyncClient = MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", "clientId")

        var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
        var duration = Duration.second * 30
        mqttConnectOptions.setKeepAliveInterval(duration)

        let connectToken = mqttClient.connect(mqttConnectOptions, None, None)
        connectToken.waitForCompletion()

        let subToken = mqttClient.subscribe(["id_89_6361091"], [2], None, None, None)
        subToken.waitForCompletion()

        println(subToken.isComplete()) // true
        println(subToken.getMessageId()) // 1
```

#### unsubscribe
    unsubscribe(topicFilter: String, userContext: ?Any, callback: ?IMqttActionListener): IMqttToken

取消订阅

参数：
| 参数名         | 类型                  | 必填      | 说明                        |
|----------------|----------------------|-----------|-----------------------------|
| topicFilter    | String               | 是        | 主题                         |
| userContext    | ?Any                 | 否        | 用户上下文                   |
| callback       | ?IMqttActionListener | 否        | 回调监听                     |

返回值：
| 类型               | 说明                  | 
|--------------------|----------------------|
| IMqttToken         | IMqttToken对象       |

示例：
```typescript
        var mqttClient: MqttAsyncClient = MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", "clientId")

        var mqttConnectOptions: MqttConnectOptions = MqttConnectOptions()
        var duration = Duration.second * 30
        mqttConnectOptions.setKeepAliveInterval(duration)

        let connectToken = mqttClient.connect(mqttConnectOptions, None, None)
        connectToken.waitForCompletion()

        let subToken = mqttClient.subscribe(["id_89_6361091"], [2], None, None, None)
        subToken.waitForCompletion()

        let unSubToken = mqttClient.unsubscribe(["id_89_6361091"], None, None)
        unSubToken.waitForCompletion()

        println(unSubToken.isComplete()) // true
        println(unSubToken.getMessageId()) // 2
        println(unSubToken.getTopics().getOrThrow()) // [id_89_6361091]
```

#### IMqttActionListener
    func onSuccess(asyncActionToken: IMqttToken): Unit

订阅连接等动作成功的回调

参数：
| 参数名          | 类型                  | 必填      | 说明                        |
|-----------------|----------------------|-----------|-----------------------------|
| asyncActionToken| IMqttToken           | 是        | 绑定的IMqttToken对象         |


示例：
```typescript
main() {
        var mqttClient: MqttAsyncClient = MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", "clientId")

        let connectToken = mqttClient.connect(mqttConnectOptions, None, onConnect())
        connectToken.waitForCompletion()
}

class onConnect <: IMqttActionListener {
    public func onSuccess(token: IMqttToken): Unit {
        println("onConnect: onSuccess")
        try {
            token.getClient().getOrThrow().subscribe("id_89_6361091", 2, None, None, None)
        } catch (exception: Exception) {
            println(exception.toString())
        }
    }

    public func onFailure(asyncActionToken: IMqttToken, exception: Exception): Unit {
        println("onConnect: onFailure")
    }
}

```

#### IMqttMessageListener
    func messageArrived(topic: String, message: MqttMessage): Unit

订阅完成后 收到服务端消息的回调

参数：
| 参数名 | 类型        | 必填      | 说明         |
|--------|------------|-----------|--------------|
| topic  | String     | 是        | 订阅的主题    |
| message| MqttMessage| 是        | 收到的负载信息|


示例：
```typescript
main(){
        var mqttClient: MqttAsyncClient = MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", "clientId")

        let connectToken = mqttClient.connect(MqttConnectOptions(), None, None)
        connectToken.waitForCompletion()

        let subToken = mqttClient.subscribe(["id_89_6361091"], [2], None, None, myListener())
        subToken.waitForCompletion()
}

class myListener <: IMqttMessageListener {

    public func messageArrived(topic: String, message: MqttMessage): Unit {
        let msgstr: String = String.fromUtf8(message.getPayload())
        @Assert(topic, "id_89_6361091")
    }
}
```

#### disconnect
    func disconnect(): IMqttToken

订阅完成后 收到服务端消息的回调

返回值：
| 类型               | 说明                  | 
|--------------------|----------------------|
| IMqttToken         | IMqttToken对象       |

示例：
```typescript
        var mqttClient: MqttAsyncClient = MqttAsyncClient.build("ws://broker.emqx.io:8083/mqtt", "clientId")

        let connectToken = mqttClient.connect(MqttConnectOptions(), None, None)
        connectToken.waitForCompletion()

        let subToken = mqttClient.subscribe(["id_89_6361091"], [2], None, None, None)
        subToken.waitForCompletion()

        let unSubToken = mqttClient.unsubscribe(["id_89_6361091"], None, None)
        unSubToken.waitForCompletion()

        let disconnectToken = mqttClient.disconnect(None, None)
        disconnectToken.waitForCompletion()
```

#### NetworkModuleService

    public static func createInstance(address: String, options: MqttConnectOptions, clientId: String): NetworkModule

根据不同的URI地址生成对应的NetworkModule对象 适配不同的连接方式 （tcp webSocket..）

参数：
| 参数名   | 类型               | 必填      | 说明      |
|----------|-------------------|-----------|-----------|
| address  | String            | 是        | URI地址    |
| options  | MqttConnectOptions| 是        | 连接配置对象|
| clientId | String            | 是        | 客户端id   |


示例：
```typescript
        let brokerUri = "tcp://localhost:666"
        let options = MqttConnectOptions()
        options.setConnectionTimeout(Duration.second * 234)
        let clientId = ""

        let result: NetworkModule = NetworkModuleService.createInstance(brokerUri, options, clientId)

        @Assert(result is TCPNetworkModule)
        @Assert(brokerUri, result.getServerURI())
```

#### MqttConnectOptions
    func disconnect(): IMqttToken

创建客户端可选参数的类型和可选范围

| 参数名            | 类型         | 必填      | 说明                   |
|-------------------|-------------|-----------|------------------------|
| mqttVersion       | Int64       | 否        | 版本                   |
| cleanSession      | Bool        | 否        | 是否记录客户端的状态    |
| connectionTimeout | Duration    | 否        | 设置连接超时时间        |
| keepAliveInterval | Duration    | 否        | 保持活动间隔           |
| willMessage       | ?MqttMessage| 否        | 遗嘱信息              |
| userpass          | ?Array<Rune>| 否        | 密码                  |
| userName          | ?String     | 否        | 用户名                |
| serverURIs        | ?Array<String>| 否      | 客户端连接到的服务器url|

## <img alt="" src="./doc/assets/readme-icon-contribute.png" style="display: inline-block;" width=3%/> 参与贡献

欢迎给我们提交PR，欢迎给我们提交Issue，欢迎参与任何形式的贡献。
