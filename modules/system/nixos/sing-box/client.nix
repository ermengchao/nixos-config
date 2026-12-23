{
  ports,
  secret,
  serverName,
  vmessTransport,
}:

let
  base = builtins.fromJSON (builtins.readFile ./client-base.json);
  tls = {
    enabled = true;
    server_name = serverName;
  };

  outbound =
    tag: type: settings:
    {
      inherit tag type;
      server = serverName;
      server_port = ports.${type};
      domain_resolver = "dns-local";
    }
    // settings;

  nodes = [
    (outbound "Japan 01" "anytls" {
      inherit tls;
      password = secret "anytls";
    })
    (outbound "Japan 02" "hysteria2" {
      inherit tls;
      password = secret "hysteria2";
    })
    (outbound "Japan 03" "shadowsocks" {
      method = "2022-blake3-aes-128-gcm";
      password = secret "shadowsocks";
    })
    (outbound "Japan 04" "snell" {
      version = 6;
      psk = secret "snell";
      reuse = true;
    })
    (outbound "Japan 05" "trojan" {
      inherit tls;
      password = secret "trojan";
    })
    (outbound "Japan 06" "tuic" {
      uuid = secret "tuic";
      password = secret "tuic";
      congestion_control = "bbr";
      zero_rtt_handshake = false;
      tls = tls // {
        alpn = [ "h3" ];
      };
    })
    (outbound "Japan 07" "vmess" {
      inherit tls;
      server_port = 443;
      uuid = secret "vmess";
      security = "auto";
      alter_id = 0;
      tcp_fast_open = true;
      transport = vmessTransport // {
        headers.Host = serverName;
      };
    })
  ];
  nodeTags = map (node: node.tag) nodes;
  selector = tag: {
    inherit tag;
    type = "selector";
    default = "Proxy";
    outbounds = [
      "Proxy"
      "Direct"
    ];
  };
in
base
// {
  dns = base.dns // {
    servers = base.dns.servers ++ [
      {
        type = "udp";
        tag = "dns-tailnet";
        server = "100.100.100.100";
        bind_interface = "tailscale0";
      }
    ];
  };
  inbounds = [
    {
      tag = "socks-in";
      type = "socks";
      listen = "::";
      listen_port = ports.socks;
    }
    {
      tag = "http-in";
      type = "http";
      set_system_proxy = false;
      listen = "::";
      listen_port = ports.http;
    }
    {
      type = "tun";
      tag = "tun-in";
      interface_name = "sing-box";
      auto_route = true;
      auto_redirect = true;
      strict_route = false;
      dns_mode = "hijack";
      address = [
        "172.18.0.1/30"
        "fdfe:dcba:9876::1/126"
      ];
      loopback_address = [ "10.7.0.1" ];
      route_address = [
        "0.0.0.0/1"
        "128.0.0.0/1"
        "::/1"
        "8000::/1"
      ];
      route_exclude_address = [ "224.0.0.0/4" ];
      platform.http_proxy = {
        enabled = true;
        server = "127.0.0.1";
        server_port = ports.http;
        bypass_domain = [
          "127.0.0.1"
          "192.168.0.0/16"
          "10.0.0.0/8"
          "172.16.0.0/12"
          "100.64.0.0/10"
          "fd7a:115c:a1e0::/48"
          "17.0.0.0/8"
          "169.254.0.0/16"
          "0.0.0.0"
          "localhost"
          "*.local"
          "*.taileee60e.ts.net"
          "*.tailscale.io"
          "*.crashlytics.com"
        ];
        match_domain = [ ];
      };
    }
  ];
  outbounds = [
    {
      tag = "Direct";
      type = "direct";
    }
    {
      tag = "Proxy";
      type = "selector";
      outbounds = [ "Auto" ] ++ nodeTags;
      default = "Auto";
    }
    {
      tag = "Auto";
      type = "urltest";
      outbounds = nodeTags;
      url = "http://www.google.com/generate_204";
      interval = "300s";
    }
  ]
  ++ nodes
  ++ map selector [
    "AI"
    "Game"
    "Media"
    "Final"
  ]
  ++ [
    {
      tag = "Mac mini";
      type = "snell";
      version = 6;
      server = "mac-mini.taileee60e.ts.net";
      server_port = ports.snell;
      psk = secret "snell";
      mode = "default";
      reuse = true;
      detour = "Tailnet";
      domain_resolver = "dns-tailnet";
    }
    {
      tag = "Exit Node";
      type = "selector";
      outbounds = [
        "Tailnet"
        "Mac mini"
      ];
      default = "Tailnet";
    }
    {
      type = "direct";
      tag = "Tailnet";
      bind_interface = "tailscale0";
      domain_resolver = "dns-tailnet";
    }
  ];
}
