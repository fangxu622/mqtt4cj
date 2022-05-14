import mqtt.*

func on_connect(rc:Int64)
{
    println("链接")
    println("Connected with result code: ${rc}")
}

func on_subscribe(mid:Int64, granted_qos:Int64)
{
    println("订阅")
    println("On Subscribed QOS: ${granted_qos}, id: ${mid}");
}

func on_unsubscribe(mid:Int64, granted_qos:Int64)
{
    println("取消订阅")
    println("On unSubscribed: QOS: ${granted_qos}, id: ${mid}");
}

func on_publish(mid:Int64)
{
    println("发布消息")
    println("On onPublish: id = ${mid}");
}

func on_message(a:MsgData)
{
    println("消息内容")
    println("${a.topic} ${a.playload}");
}

main()
{
    
    var mqtt=MQTT("121.40.120.131", 1883,"RAY");
    mqtt.on_connect = on_connect;
    mqtt.on_subscribe = on_subscribe;
    mqtt.on_unsubscribe = on_unsubscribe;
    mqtt.on_publish = on_publish;
    mqtt.on_message = on_message;
    
    //mqtt.username_pw_set("RAY",password:"RAYRAY");
    mqtt.will_set("test1",playload:"晚上好",qos:1,retain:true)
    mqtt.connect(100)
    mqtt.subscribe("test3", qos:1);
    mqtt.loop_start()
    
    // sleep(30000 * 1000 * 1000);
    // for(i in 1..10)
    // {
    //     mqtt.publish("test1",playload:"hello ${i}",qos:2, retain:true);
    //     sleep(5000 * 1000 * 1000);
    // }
   // mqtt.loop_forever();
    //mqtt.unsubscribe("mqtt11");
    sleep(20000 * 1000 * 1000);
    mqtt.disconnect();
}