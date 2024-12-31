# V2Fly(V2ray)

## 安装

下载地址：https://github.com/v2fly/v2ray-core/releases

```sh
# 下载二进制包
wget https://github.com/v2fly/v2ray-core/releases/download/v5.22.0/v2ray-linux-64.zip

# 解压安装
unzip v2ray-linux-64.zip -d /usr/local/v2ray

# 设置权限
chmod +x /usr/local/v2ray/v2ray
```

## 服务端配置

```json
{
  "log": {
    "loglevel": "warning"
  },
  "inbounds": [
    {
      "port": 6666, // 服务器监听端口
      "listen": "0.0.0.0", // 监听所有的网络连接
      "protocol": "vmess",
      "settings": {
        "clients": [
          {
            "id": "b831381d-6324-4d53-ad4f-8cda48b30811"
          }
        ]
      }
    }
  ],
  "outbounds": [
    {
      "protocol": "freedom"
    }
  ]
}
```

## 启动 V2Ray

### 将 V2Ray 设置为系统服务

将上一步 `服务端配置` 复制到 `/usr/local/etc/v2ray/config.json`

```sh
# 创建配置文件
mkdir -p /usr/local/etc/v2ray/ && touch /usr/local/etc/v2ray/config.json

# 编辑配置文件
vi /usr/local/etc/v2ray/config.json
```

创建软连接

```sh
ln -s /usr/local/v2ray/v2ray /usr/local/bin/v2ray
```

配置 systemd

```sh
# 拷贝 systemd 配置文件
cp /usr/local/v2ray/systemd/system/v2ray.service /etc/systemd/system/
# 重新载入配置
systemctl daemon-reload
# 开机自启动
systemctl enable v2ray
```

启动 v2ray

```sh
systemctl start v2ray
```

查看状态

```sh
systemctl status v2ray
```

## 客户端配置

```json
{
  "inbounds": [
    {
      "port": 1080, // SOCKS 代理端口，在浏览器中需配置代理并指向这个端口
      "listen": "127.0.0.1",
      "protocol": "socks",
      "settings": {
        "udp": true
      }
    }
  ],
  "outbounds": [
    {
      "protocol": "vmess",
      "settings": {
        "vnext": [
          {
            "address": "xx.xx.xx.xx", // 服务器地址，请修改为你自己的服务器 ip 或域名
            "port": 6666, // 服务器端口
            "users": [
              {
                "id": "b831381d-6324-4d53-ad4f-8cda48b30811"
              }
            ]
          }
        ]
      }
    },
    {
      "protocol": "freedom",
      "tag": "direct"
    }
  ],
  "routing": {
    "domainStrategy": "IPOnDemand",
    "rules": [
      {
        "type": "field",
        "ip": ["geoip:private"],
        "outboundTag": "direct"
      }
    ]
  }
}
```

### 参考

- [官网：https://www.v2fly.org](https://www.v2fly.org)
