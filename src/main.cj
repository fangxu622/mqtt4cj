import mqtt.*

func on_connect(a:Int64)
{
    println("s :${a}");
}

func main()
{
    
    var mqtt=MQTT("121.40.120.131", 1883,"RAY");
    mqtt.on_connect = on_connect;
    //mqtt.username_pw_set("RAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAYRAY",password:"RAYRAYRAYRAYRAYRAYRAYRAYRAY");
    mqtt.connect(100)
    sleep(10000 * 1000 * 1000);
    mqtt.disconnect();
    sleep(30000 * 1000 * 1000);
    // var buffer:Array<UInt8>=[0x10,0x0F,0x00,0x04,0x4D,0x51,0x54,0x54,0x04,0x02,0x00,0x64,0x00,0x03,0x52,0x41,0x59];
    // println("");
    // for(i in buffer)
    // {
    //     print("${i} ");
    // }

}