import mqtt.*

func on_connect(a:Int64)
{
    println("s :${a}");
}

func on_subscribe(a:Int64,b:Int64)
{
    println("s: ${a}, id: ${b}");
}

func on_unsubscribe(a:Int64)
{
    println("uns:id: ${a}");
}

func on_publish(a:Int64)
{
    println("p:id: ${a}");
}

func on_message(a:MsgData)
{
    println("m ${a.topic} ${a.playload}");
}

func main()
{
    
    var mqtt=MQTT("121.40.120.131", 1883,"RAY");
    mqtt.on_connect = on_connect;
    mqtt.on_subscribe = on_subscribe;
    mqtt.on_unsubscribe = on_unsubscribe;
    mqtt.on_publish = on_publish;
    mqtt.on_message = on_message;
    
    //mqtt.username_pw_set("RAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAY",password:"RAYRAYRAYRAYRAYRAYRAYRAYRAY");
    mqtt.connect(100)
    mqtt.subscribe("mqtt11", qos:1);
    mqtt.loop_forever();
    sleep(100000 * 1000 * 1000);
    // mqtt.unsubscribe("mqtt11");
    // sleep(30000 * 1000 * 1000);
    // for(i in 1..10)
    // {
    //     mqtt.publish("mqtt11",playload:"tsm",qos:1);
    //     sleep(5000 * 1000 * 1000);
    // }
    mqtt.disconnect();
    sleep(10000 * 1000 * 1000);
}