package mqtt

from std import socket.*
from std import collection.*


class MsgType
{
    static let CONNECT:UInt8 = 0x10
    static let CONNACK:UInt8 = 0x20
    static let SUBSCRIBE:UInt8 = 0x82
    static let SUBACK:UInt8 = 0x90
    static let UNSUBSCRIBE:UInt8 = 0xA2
    static let UNSUBACK:UInt8 = 0xB0
    static let PUBACK:UInt8 = 0x40
    static let PUBLISH:UInt8 = 0x3
    static let PUBLISH_QOS0:UInt8 = 0x30
    static let PUBLISH_QOS1:UInt8 = 0x32
    static let PUBLISH_QOS2:UInt8 = 0x34
    static let PUBREC:UInt8 = 0x50
    static let PUBREL:UInt8 = 0x62
    static let PUBCOMP:UInt8 = 0x70
}

public class MsgVersion
{
    static let MQTT3_1:UInt8 = 0x04
}

public class MsgData
{
    public var topic:String;
    public var playload:String;
    public init(topic:String,playload:String)
    {
        this.topic = topic;
        this.playload = playload;
    }
}


public class MQTT
{
    var s:Socket
    var client_id:String
    var protocol:UInt8
    var password:String
    var username:String
    var mid:Int64
    var IsConnect:Bool
    var willTopic:String
    var willPlayload:String
    var willQos:Int64
    var willRetain:Bool

    public var on_connect: (Int64) -> Unit = {rc => println("connect: ${rc}") };
    public var on_disconnect: (Int64) -> Unit = {rc => println("disconnect: ${rc}") };
    public var on_subscribe: (Int64, Int64) -> Unit = {mid, granted_qos => println("subscribe: ${granted_qos}, id: ${mid}") };
    public var on_unsubscribe: (Int64, Int64) -> Unit = {mid, granted_qos => println("unsubscribe: id: ${mid}") };
    public var on_publish: (Int64) -> Unit = {mid => println("publish: id: ${mid}") };
    public var on_message:(MsgData) -> Unit = {msg => println("topic: ${msg.topic} msg: ${msg.playload}") };

    public init(ip:String, port:UInt16, client_id:String, protocol!:UInt8=MsgVersion.MQTT3_1)
    {
        s=Socket(SocketNet.TCP, ip, port);
        IsConnect = true
        this.client_id = client_id;
        this.protocol = protocol;
        this.password = "";
        this.username = "";
        willTopic = ""
        willPlayload = ""
        willQos = 0
        willRetain = false
        this.mid = 0;
    }

    public func will_set(topic: String, playload! : String = "", qos! : Int64 = 0, retain! :Bool = false)
    {
        willTopic = topic
        willPlayload = playload
        willQos = qos
        willRetain = retain
    }

    public func username_pw_set(username: String, password! : String = "")
    {
        this.username = username;
        this.password = password;
    }
    
    public func connect(keepalive: UInt16)
    {
        s.connect()

        var buf=ArrayList<UInt8>();

        //MQTT
        let mqtt:Array<UInt8> = [0x00, 0x04, 0x4D, 0x51, 0x54, 0x54];
        for(i in mqtt)
        {
            buf.append(i)
        }

        //version
        buf.append(protocol);
        
        //Connect Flags
        var connect_flag:UInt8 = 0x02;
        if(username.size() > 0)
        {
            connect_flag |= 0x80;
        }
        if(password.size() > 0)
        {
            connect_flag |= 0x40;
        }
        if(willTopic.size() > 0)
        {
            connect_flag |= 0x04
            if(willRetain)
            {
                connect_flag |= 0x20
            }
            if(willQos==1)
            {
                connect_flag |= 0x08
            }
            else if(willQos == 2)
            {
                connect_flag |= 0x10
            }
        }
        buf.add(connect_flag);
        
        //keepalive
        buf.add(UInt8(keepalive >> 8));
        buf.add(UInt8(keepalive & 0xFF));

        //client_id
        var clientIdByte = client_id.toUtf8Array()
        var client_id_len = clientIdByte.size();
        buf.add(UInt8(client_id_len >> 8));
        buf.add(UInt8(client_id_len & 0xFF));
        for(i in clientIdByte)
        {
            buf.add(UInt8(i));
        }

        //will msg
        if(willTopic.size() > 0)
        {
            //topic
            var topicByte = willTopic.toUtf8Array();
            var topic_len = topicByte.size();
            buf.add(UInt8(topic_len >> 8));
            buf.add(UInt8(topic_len & 0xFF));
            for(i in topicByte)
            {
                buf.add(UInt8(i));
            }

            //topic
            var playloadByte = willPlayload.toUtf8Array();
            var playload_len = playloadByte.size();
            buf.add(UInt8(playload_len >> 8));
            buf.add(UInt8(playload_len & 0xFF));
            for(i in playloadByte)
            {
                buf.add(UInt8(i));
            }
        }
        //username
        if(username.size() > 0)
        {
            var username_len = username.size();
            buf.add(UInt8(username_len >> 8));
            buf.add(UInt8(username_len & 0xFF));
            for(i in username)
            {
                buf.add(UInt8(ord(i)));
            }
        }

        //password
        if(password.size() > 0)
        {
            var password_len = password.size();
            buf.add(UInt8(password_len >> 8));
            buf.add(UInt8(password_len & 0xFF));
            for(i in password)
            {
                buf.add(UInt8(ord(i)));
            }
        }

        //data length
        var data_len = Array<UInt8>(4, item: 0);
        var buf_len = buf.size();
        var p = 0;
        data_len[p] = UInt8(buf_len & 0X7F);

        while(buf_len > 0x7F)
        {
            data_len[p] = data_len[p] | 0x80;
            buf_len = buf_len >> 7;
            p++;
            data_len[p] = UInt8(buf_len & 0X7F);
        }

        //buffer_write
        var buffer_write = Array<UInt8>(buf.size() + p + 2, item: 0);

        buffer_write[0] = MsgType.CONNECT;
        var l = 1;
        var p1 = 0;
        while(p1 <= p)
        {
            buffer_write[l] = UInt8(data_len[p1]);
            l++;
            p1++;
        }
        for(i in buf)
        {
            buffer_write[l] = i;
            l++;
        }

        // for(i in buffer_write)
        // {
        //     print("${i} ");
        // }

        //send
        //println(buffer_write)
        var res = s.write(buffer_write);


        // var buffer_out = Array<UInt8>(4, item: 0)
        // res = s.read(buffer_out);

        // on_connect(Int64(buffer_out[3]));
    }

    public func disconnect()
    {
        let buffer_write:Array<UInt8> = [0xE0, 0x00];
        var res = s.write(buffer_write);
        IsConnect = false
        s.close();
        on_disconnect(0);
    }

    public func subscribe(topic:String, qos! :Int64 = 0)
    {
        var buf = Buffer<UInt8>(1024);

        //id
        buf.add(UInt8(mid >> 8));
        buf.add(UInt8(mid & 0xFF));
        mid++;

        //topic
        var topicByte = topic.toUtf8Array();
        var topic_len = topicByte.size();
        buf.add(UInt8(topic_len >> 8));
        buf.add(UInt8(topic_len & 0xFF));
        for(i in topicByte)
        {
            buf.add(UInt8(i));
        }

        //QOS
        buf.add(UInt8(qos));


        //data length
        var data_len = Array<UInt8>(4, item: 0);
        var buf_len = buf.size();
        var p = 0;
        data_len[p] = UInt8(buf_len & 0X7F);
        while(buf_len > 0x7F)
        {
            data_len[p] = data_len[p] | 0x80;
            buf_len = buf_len >> 7;
            p++;
            data_len[p] = UInt8(buf_len & 0X7F);
        }

        //buffer_write
        var buffer_write = Array<UInt8>(buf.size() + p + 2, item: 0);

        buffer_write[0] = MsgType.SUBSCRIBE;

        var l = 1;
        
        var p1 = 0;
        while(p1 <= p)
        {
            buffer_write[l] = UInt8(data_len[p1]);
            l++;
            p1++;
        }

        for(i in buf)
        {
            buffer_write[l] = i;
            l++;
        }

        //send
        var res = s.write(buffer_write);


        // var buffer_out = Array<UInt8>(5, item: 0)
        // res = s.read(buffer_out);
        // on_subscribe(Int64(buffer_out[4]), (Int64(buffer_out[2])<<8) + Int64(buffer_out[3]));
    }

    public func unsubscribe(topic: String)
    {
        var buf = Buffer<UInt8>(1024);

        //id
        buf.add(UInt8(mid >> 8));
        buf.add(UInt8(mid & 0xFF));
        mid++;

        //topic
        var topicByte = topic.toUtf8Array();

        var topic_len = topicByte.size();
        buf.add(UInt8(topic_len >> 8));
        buf.add(UInt8(topic_len & 0xFF));
        for(i in topicByte)
        {
            buf.add(UInt8(i));
        }

        //data length
        var data_len = Array<UInt8>(4, item: 0);
        var buf_len = buf.size();
        var p = 0;
        data_len[p] = UInt8(buf_len & 0X7F);
        while(buf_len > 0x7F)
        {
            data_len[p] = data_len[p] | 0x80;
            buf_len = buf_len >> 7;
            p++;
            data_len[p] = UInt8(buf_len & 0X7F);
        }

        //buffer_write
        var buffer_write = Array<UInt8>(buf.size() + p + 2, item: 0);

        buffer_write[0] = MsgType.UNSUBSCRIBE;

        var l = 1;
        
        var p1 = 0;
        while(p1 <= p)
        {
            buffer_write[l] = UInt8(data_len[p1]);
            l++;
            p1++;
        }

        for(i in buf)
        {
            buffer_write[l] = i;
            l++;
        }

        //send
        var res = s.write(buffer_write);

        
        // var buffer_out = Array<UInt8>(4, item: 0)
        // res = s.read(buffer_out);
        // on_unsubscribe((Int64(buffer_out[2])<<8) + Int64(buffer_out[3]));

    }

    public func publish(topic: String, playload!: String = "", qos!: Int64 = 0, retain!: Bool = false)
    {
        //println(playload)
        
        var buf = Buffer<UInt8>(1024);

        var topicByte = topic.toUtf8Array();

        //topic
        var topic_len = topicByte.size();
        buf.add(UInt8(topic_len >> 8));
        buf.add(UInt8(topic_len & 0xFF));
        for(i in topicByte)
        {
            buf.add(UInt8(i));
        }

        var playloadByte = playload.toUtf8Array();

        //id qos==0时不用id
        if(qos!=0)
        {
            buf.add(UInt8(mid >> 8));
            buf.add(UInt8(mid & 0xFF));
            
            mid++;
        }

        //playload
        for(i in playloadByte)
        {
            buf.add(UInt8(i));
        }

        //data length
        var data_len = Array<UInt8>(4, item: 0);
        var buf_len = buf.size();
        var p = 0;
        data_len[p] = UInt8(buf_len & 0X7F);
        while(buf_len > 0x7F)
        {
            data_len[p] = data_len[p] | 0x80;
            buf_len = buf_len >> 7;
            p++;
            data_len[p] = UInt8(buf_len & 0X7F);
        }

        //buffer_write
        var buffer_write = Array<UInt8>(buf.size() + p + 2, item: 0);

        if(qos==0)
        {
            buffer_write[0] = MsgType.PUBLISH_QOS0;
        }
        else if(qos==1)
        {
            buffer_write[0] = MsgType.PUBLISH_QOS1;
        }
        else if(qos==2)
        {
            buffer_write[0] = MsgType.PUBLISH_QOS2;
        }

        if(retain)
        {
            buffer_write[0] += 1
        }
        
        var l = 1;
        
        var p1 = 0;
        while(p1 <= p)
        {
            buffer_write[l] = UInt8(data_len[p1]);
            l++;
            p1++;
        }

        for(i in buf)
        {
            buffer_write[l] = i;
            l++;
        }

        //send
        
        
        var res = s.write(buffer_write);

        if(qos==0)
        {
            on_publish(mid);
            mid++;
        }

        // var buffer_out = Array<UInt8>(4, item: 0)
        // res = s.read(buffer_out);
        // on_publish((Int64(buffer_out[2])<<8) + Int64(buffer_out[3]));
    }

    public func publishRelease(MSB:UInt8, LSB:UInt8)
    {
        var buffer_write = Array<UInt8>(4, item: 0);
        buffer_write[0] = MsgType.PUBREL
        buffer_write[1] = 2
        buffer_write[2] = MSB
        buffer_write[3] = LSB
        var res = s.write(buffer_write);
    }

    public func publishBack(MSB:UInt8, LSB:UInt8)
    {
        var buffer_write = Array<UInt8>(4, item: 0);
        buffer_write[0] = MsgType.PUBACK
        buffer_write[1] = 2
        buffer_write[2] = MSB
        buffer_write[3] = LSB
        var res = s.write(buffer_write);
    }

    public func publishReceive(MSB:UInt8, LSB:UInt8)
    {
        var buffer_write = Array<UInt8>(4, item: 0);
        buffer_write[0] = MsgType.PUBREC
        buffer_write[1] = 2
        buffer_write[2] = MSB
        buffer_write[3] = LSB
        var res = s.write(buffer_write);
    }

    public func publishComplete(MSB:UInt8, LSB:UInt8)
    {
        var buffer_write = Array<UInt8>(4, item: 0);
        buffer_write[0] = MsgType.PUBCOMP
        buffer_write[1] = 2
        buffer_write[2] = MSB
        buffer_write[3] = LSB
        var res = s.write(buffer_write);
    }

    public func loop_start()
    {
        spawn { =>
            loop_forever();
        }
    }

    public func loop_forever()
    {
        var ControlType =  Array<UInt8>(1, item: 0)

        while(true)
        {
            var res = s.read(ControlType);
            var msgtype = ControlType[0]
            
            // if (!IsConnect)
            // {
            //     break;
            // }

            var l = 0;

            //Remaining Length
            var len = 0;
            var PacketLen =  Array<UInt8>(1, item: 0)
            do
            {
                res = s.read(PacketLen);
                if(PacketLen[0]>127) 
                {
                    len +=(Int64(PacketLen[0])-128) << 7*l;
                }
                else
                {
                    len +=Int64(PacketLen[0]) << 7*l;
                }
                l++
            } while(PacketLen[0] > 127);

            l=0

            //read Remaining Content
            var buffer_out = Array<UInt8>(len, item: 0)
            res = s.read(buffer_out)

            if(msgtype==MsgType.CONNACK)
            {
                on_connect(Int64(buffer_out[0]));
            }
            else if(msgtype==MsgType.SUBACK)
            {
                on_subscribe((Int64(buffer_out[0])<<8) + Int64(buffer_out[1]), Int64(buffer_out[2]));
            }
            else if(msgtype==MsgType.UNSUBACK)
            {
                on_unsubscribe((Int64(buffer_out[0])<<8) + Int64(buffer_out[1]),Int64(buffer_out[2]));
            }
            else if(msgtype==MsgType.PUBACK)
            {
                on_publish((Int64(buffer_out[0])<<8) + Int64(buffer_out[1]));
            }
            else if(msgtype==MsgType.PUBREC)
            {
                //send PUBREL
                publishRelease(buffer_out[0], buffer_out[1])
            }
            else if(msgtype==MsgType.PUBCOMP)
            {
                var id = (Int64(buffer_out[0])<<8) + Int64(buffer_out[1])
                on_publish(id);
            }
            else if((msgtype>>4) == 3)
            {
                //println(msgtype);
                var playload:String=""
                var topic:String = "";
                var topic_len = (Int64(buffer_out[l]) << 8) + Int64(buffer_out[l+1]);
                l+=2;

                topic = String.fromUtf8(buffer_out,start: l,length: topic_len)

                l+=topic_len

                if(msgtype==MsgType.PUBLISH_QOS1)
                {
                    publishBack(buffer_out[l], buffer_out[l+1])
                    l+=2
                }
                else if(msgtype==MsgType.PUBLISH_QOS2)
                {
                    publishReceive(buffer_out[l], buffer_out[l+1])
                    l+=2
                }
                playload = String.fromUtf8(buffer_out,start: l,length: len-l)
                var msg = MsgData(topic,playload);

                on_message(msg);
            }
            else if(msgtype==MsgType.PUBREL)
            {
                publishComplete(buffer_out[0], buffer_out[1])
            }
            else
            {
                println(buffer_out)
            }
        }
    }
}