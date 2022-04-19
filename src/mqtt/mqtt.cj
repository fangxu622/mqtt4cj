package mqtt

from std import net.*
from std import collection.*

class MsgType
{
    static let CONNECT:UInt8 = 0x10;
}

class MsgVersion
{
    static let MQTT3_1:UInt8 = 0x04;
}


public class MQTT
{
    var s:Socket;
    var client_id:String;
    var protocol:UInt8;
    var password:String;
    var username:String;

    public var on_connect: (Int64) -> Unit = {a => print("${a}") };

    public init(ip:String,port:UInt16,client_id:String,protocol!:UInt8=MsgVersion.MQTT3_1)
    {
        s=Socket(SocketNet.TCP,ip,port);
        this.client_id = client_id;
        this.protocol = protocol;
        this.password = "";
        this.username = "";
    }

    public func username_pw_set(username:String,password!:String="")
    {
        this.username = username;
        this.password = password;
    }
    
    public func connect(keepalive:UInt16)
    {
        s.connect()

        var buf=Buffer<UInt8>(1024);

        //MQTT
        let mqtt:Array<UInt8> = [0x00,0x04,0x4D,0x51,0x54,0x54];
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
        var data_len=Array<UInt8>(4,item:0);
        var buf_len = buf.size();
        var p = 0;
        data_len[p] = UInt8(buf_len & 0X7F);

        while(buf_len > 0x7F)
        {
            data_len[p] = data_len[p]|0x80;
            buf_len = buf_len >>7;
            p++;
            data_len[p] = UInt8(buf_len & 0X7F);
        }
        var buffer_write=Array<UInt8>(buf.size()+p+2,item:0);

        buffer_write[0] = MsgType.CONNECT;

        var l = 1;
        
        var p1=0;
        while(p1<=p)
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
        var res=s.write(buffer_write);
        var buffer_out=Array<UInt8>(4,item:0)
        res=s.read(buffer_out);


        on_connect(Int64(buffer_out[3]));

    }

    public func disconnect()
    {
        let buffer_write:Array<UInt8> = [0xE0,0x00];
        var res=s.write(buffer_write);
        s.close();
    }
}