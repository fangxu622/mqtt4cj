package mqtt

from std import net.*
from std import collection.*

class MsgType
{
    static let CONNECT:UInt8 = 0x10;
    static let SUBSCRIBE:UInt8 = 0x82;
    static let UNSUBSCRIBE:UInt8 = 0xA2;
    static let PUBLISH:UInt8 = 0x30;
}

public class MsgVersion
{
    static let MQTT3_1:UInt8 = 0x04;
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
    var s:Socket;
    var client_id:String;
    var protocol:UInt8;
    var password:String;
    var username:String;

    public var on_connect: (Int64) -> Unit = {a => print("connect: ${a}") };
    public var on_subscribe: (Int64,Int64) -> Unit = {a,b => print("subscribe: ${a}, id: ${b}") };
    public var on_unsubscribe: (Int64) -> Unit = {a => print("unsubscribe: id: ${a}") };
    public var on_publish: (Int64) -> Unit = {a => print("unsubscribe: id: ${a}") };
    public var on_message:(MsgData) -> Unit = {a => print("topic: ${a.topic} msg: ${a.playload}") };

    public init(ip:String, port:UInt16, client_id:String, protocol!:UInt8=MsgVersion.MQTT3_1)
    {
        s=Socket(SocketNet.TCP, ip, port);
        this.client_id = client_id;
        this.protocol = protocol;
        this.password = "";
        this.username = "";
    }

    public func username_pw_set(username: String, password! : String = "")
    {
        this.username = username;
        this.password = password;
    }
    
    public func connect(keepalive: UInt16)
    {
        s.connect()

        var buf=Buffer<UInt8>(1024);

        //MQTT
        let mqtt:Array<UInt8> = [0x00, 0x04, 0x4D, 0x51, 0x54, 0x54];
        for(i in mqtt)
        {
            buf.add(i)
        }

        //version
        buf.add(protocol);
        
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
        buf.add(connect_flag);
        
        //keepalive
        buf.add(UInt8(keepalive >> 8));
        buf.add(UInt8(keepalive & 0xFF));

        //client_id
        var client_id_len = client_id.size();
        buf.add(UInt8(client_id_len >> 8));
        buf.add(UInt8(client_id_len & 0xFF));
        for(i in client_id)
        {
            buf.add(UInt8(ord(i)));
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
        var res = s.write(buffer_write);
        var buffer_out = Array<UInt8>(4, item: 0)
        res = s.read(buffer_out);

        on_connect(Int64(buffer_out[3]));
    }

    public func disconnect()
    {
        let buffer_write:Array<UInt8> = [0xE0, 0x00];
        var res = s.write(buffer_write);
        s.close();
    }

    public func subscribe(topic:String, qos! :Int64 = 0)
    {
        var buf = Buffer<UInt8>(1024);

        //id
        buf.add(0x00);
        buf.add(0x0A);

        //topic
        var topic_len = topic.size();
        buf.add(UInt8(topic_len >> 8));
        buf.add(UInt8(topic_len & 0xFF));
        for(i in topic)
        {
            buf.add(UInt8(ord(i)));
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
        var buffer_out = Array<UInt8>(5, item: 0)
        res = s.read(buffer_out);
        on_subscribe(Int64(buffer_out[4]), (Int64(buffer_out[2])<<8) + Int64(buffer_out[3]));
    }

    public func unsubscribe(topic: String)
    {
        var buf = Buffer<UInt8>(1024);

        //id
        buf.add(0x00);
        buf.add(0x0A);

        //topic
        var topic_len = topic.size();
        buf.add(UInt8(topic_len >> 8));
        buf.add(UInt8(topic_len & 0xFF));
        for(i in topic)
        {
            buf.add(UInt8(ord(i)));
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
        var buffer_out = Array<UInt8>(4, item: 0)
        res = s.read(buffer_out);
        on_unsubscribe((Int64(buffer_out[2])<<8) + Int64(buffer_out[3]));

    }

    public func publish(topic: String, playload!: String = "",qos!: Int64 = 0)
    {
        var buf = Buffer<UInt8>(1024);

        //topic
        var topic_len = topic.size();
        buf.add(UInt8(topic_len >> 8));
        buf.add(UInt8(topic_len & 0xFF));
        for(i in topic)
        {
            buf.add(UInt8(ord(i)));
        }

        //playload qos==0时不用len
        if(qos!=0)
        {
            var playload_len = playload.size();
            buf.add(UInt8(playload_len >> 8));
            buf.add(UInt8(playload_len & 0xFF));
        }
        for(i in playload)
        {
            buf.add(UInt8(ord(i)));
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

        buffer_write[0] = MsgType.PUBLISH;
        if(qos==1)
        {
            buffer_write[0] += 2;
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
        var buffer_out = Array<UInt8>(4, item: 0)
        res = s.read(buffer_out);
        on_publish((Int64(buffer_out[2])<<8) + Int64(buffer_out[3]));
    }

    public func loop_forever()
    {
        while(true)
        {
            var buffer_out = Array<UInt8>(1024, item: 0)

            var res = s.read(buffer_out);

            if(buffer_out[0]==0x30)
            {
                var l = 0;
                var len = 0;
                do
                {
                    l++;
                    if(buffer_out[l]>127) 
                    {
                        len +=(Int64(buffer_out[l])-128) << 7*(l-1);
                    }
                    else
                    {
                        len +=Int64(buffer_out[l]) << 7*(l-1);
                    }
                } while(buffer_out[l] > 127);
                
                l++;
                var head_len = l;
                var playload:String=""
                var topic:String = "";
                var topic_len = (Int64(buffer_out[l]) << 8) + Int64(buffer_out[l+1]);
                l+=2;
                
                for(i in 0..topic_len)
                {
                    var c = chr(UInt32(buffer_out[l]))
                    topic += c;
                    l++;
                }

                while(l<len+head_len)
                {
                    var c = chr(UInt32(buffer_out[l]))
                    playload += c;
                    l++;
                }
                var msg = MsgData(topic,playload);

                on_message(msg);
                
            }

        }
    }
}