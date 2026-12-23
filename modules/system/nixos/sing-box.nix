{
  config,
  lib,
  pkgs,
  systemData,
  utils,
  ...
}:

let
  cfg = config.ermengchao.sing-box;
  isClient = cfg.profile == "client";

  # Ports of the existing endpoints configured by chezmoi.
  ports = {
    socks = 1080;
    http = 8080;
    clashApi = 2001;
    shadowtls = 2443;
    anytls = 2008;
    hysteria2 = 2009;
    naive = 2010;
    shadowsocks = 2011;
    snell = 2012;
    trojan = 2013;
    tuic = 2015;
    inherit (systemData.ports.proxy) vmess;
  };

  proxyReference = protocol: "op://Development/Proxy/${protocol}/password";
  references =
    lib.genAttrs [
      "anytls"
      "hysteria2"
      "shadowsocks"
      "snell"
      "trojan"
      "tuic"
      "vmess"
    ] proxyReference
    // {
      clashApi = "op://Development/chao/password";
    }
    // lib.optionalAttrs (!isClient) {
      naive = proxyReference "naive";
      shadowtls = proxyReference "shadowtls";
      cloudflareEmail = "op://Development/Cloudflare/email";
      cloudflareToken = "op://Development/Cloudflare/token";
    };

  secretName = name: "singBox${name}";
  secretPath = name: config.services.onepassword-secrets.accounts.default.secretPaths.${secretName name};
  secret = name: { _secret = secretPath name; };

  # VMess also uses its UUID as the WebSocket path, with a leading slash.
  vmessPath = "/run/sing-box/.vmess-path";
  vmessTransport = {
    type = "ws";
    path._secret = vmessPath;
  };

  profileSettings =
    if isClient then
      import ./sing-box/client.nix {
        inherit ports secret vmessTransport;
        serverName = "apne1-01.${systemData.domains.proxy}";
      }
    else
      import ./sing-box/server.nix {
        inherit ports secret vmessTransport;
        inherit (cfg) serverName echKeyPath;
      };

  renderConfig = pkgs.writeShellScript "sing-box-render-config" ''
    set -eu
    umask 077
    trap '${lib.getExe' pkgs.coreutils "rm"} -f -- ${vmessPath}' EXIT
    vmess_uuid=$(<${lib.escapeShellArg (secretPath "vmess")})
    printf '/%s' "$vmess_uuid" > ${vmessPath}
    ${utils.genJqSecretsReplacementSnippet config.services.sing-box.settings "/run/sing-box/config.json"}
  '';
in
{
  options.ermengchao.sing-box = {
    enable = lib.mkEnableOption "the chezmoi sing-box profile";

    profile = lib.mkOption {
      type = lib.types.enum [
        "client"
        "server"
      ];
      default = "client";
      description = "Whether to run the client with TUN and Tailnet routing or the proxy server.";
    };

    serverName = lib.mkOption {
      type = lib.types.str;
      default = "${config.networking.hostName}.${systemData.domains.proxy}";
      defaultText = lib.literalExpression ''"''${config.networking.hostName}.''${systemData.domains.proxy}"'';
      description = "Public DNS name for the server profile's ACME certificate and ShadowTLS handshake.";
    };

    echKeyPath = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/sing-box/ech/active.pem";
      description = "Runtime path to the server profile's ECH key, readable by sing-box.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.sing-box = {
      enable = true;
      settings = profileSettings // {
        experimental = {
          cache_file = {
            enabled = true;
            path = "/var/lib/sing-box/cache.db";
          }
          // lib.optionalAttrs isClient { store_fakeip = true; };
          clash_api = {
            external_controller =
              if isClient then "[::]:${toString ports.clashApi}" else "0.0.0.0:${toString ports.clashApi}";
            secret = secret "clashApi";
            default_mode = "rule";
            access_control_allow_origin = [ "*" ];
            access_control_allow_private_network = true;
          }
          // lib.optionalAttrs isClient {
            external_ui = "/var/cache/sing-box/ui";
            external_ui_download_url = "https://github.com/MetaCubeX/Yacd-meta/archive/gh-pages.zip";
            external_ui_download_detour = "Proxy";
          };
        };
      };
    };

    services.onepassword-secrets.accounts.default.secrets = lib.mapAttrs' (
      name: reference:
      lib.nameValuePair (secretName name) {
        inherit reference;
        path = "/run/opnix/sing-box/${name}";
        owner = "sing-box";
        group = "sing-box";
        mode = "0400";
        services = [ "sing-box" ];
      }
    ) references;

    systemd.services.sing-box = {
      after = lib.optional (isClient && config.services.tailscale.enable) "tailscaled.service";
      serviceConfig = {
        ExecStartPre = lib.mkForce "${renderConfig}";
        UMask = "0077";
        CacheDirectory = "sing-box";
        CacheDirectoryMode = "0700";
      };
    };
  };
}
