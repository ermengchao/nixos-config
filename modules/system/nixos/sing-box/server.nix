{
  ports,
  secret,
  serverName,
  echKeyPath,
  vmessTransport,
}:

let
  base = builtins.fromJSON (builtins.readFile ./server-base.json);
  tls = {
    enabled = true;
    server_name = serverName;
    ech = {
      enabled = true;
      key_path = echKeyPath;
    };
    certificate_provider = {
      type = "acme";
      data_directory = "/var/lib/sing-box/acme";
      domain = serverName;
      email = secret "cloudflareEmail";
      dns01_challenge = {
        provider = "cloudflare";
        api_token = secret "cloudflareToken";
      };
    };
  };

  inbound =
    type: settings:
    {
      inherit type;
      tag = "inbounds-${type}";
      listen = "::";
      listen_port = ports.${type};
    }
    // settings;
in
base
// {
  inbounds = [
    (inbound "shadowtls" {
      version = 3;
      detour = "inbounds-shadowsocks";
      users = [ { password = secret "shadowtls"; } ];
      handshake = {
        server = serverName;
        server_port = 443;
      };
      strict_mode = true;
    })
    (inbound "anytls" {
      inherit tls;
      users = [ { password = secret "anytls"; } ];
      padding_scheme = [ ];
    })
    (inbound "hysteria2" {
      inherit tls;
      up_mbps = 100;
      down_mbps = 100;
      users = [
        {
          name = "chao";
          password = secret "hysteria2";
        }
      ];
    })
    (inbound "naive" {
      inherit tls;
      users = [
        {
          username = "chao";
          password = secret "naive";
        }
      ];
    })
    (inbound "shadowsocks" {
      network = "tcp";
      method = "2022-blake3-aes-128-gcm";
      password = secret "shadowsocks";
      multiplex.enabled = true;
    })
    (inbound "snell" {
      version = 6;
      psk = secret "snell";
    })
    (inbound "trojan" {
      inherit tls;
      users = [
        {
          name = "chao";
          password = secret "trojan";
        }
      ];
      multiplex.enabled = true;
    })
    (inbound "tuic" {
      users = [
        {
          uuid = secret "tuic";
          password = secret "tuic";
        }
      ];
      congestion_control = "bbr";
      zero_rtt_handshake = false;
      tls = tls // {
        alpn = [ "h3" ];
      };
    })
    (inbound "vmess" {
      tcp_fast_open = true;
      users = [
        {
          uuid = secret "vmess";
          alterId = 0;
        }
      ];
      transport = vmessTransport // {
        max_early_data = 2560;
        early_data_header_name = "Sec-WebSocket-Protocol";
      };
      multiplex = {
        enabled = true;
        padding = true;
        brutal = {
          enabled = true;
          up_mbps = 1000;
          down_mbps = 1000;
        };
      };
    })
  ];
}
