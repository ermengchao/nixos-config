{ config, configRoot, lib, pkgs, systemData, ... }:

let
  cfg = config.services.caddy;
  inherit (systemData) domains ports;
  proxyDomain = "${config.networking.hostName}.${domains.proxy}";
in
{
  nixpkgs.overlays = [
    (import (configRoot + "/overlays/system/caddy-with-credentials.nix"))
  ];

  services.caddy = {
    enable = true;
    package = pkgs.caddy-with-credentials;

    virtualHosts.${proxyDomain}.extraConfig = ''
      @vmess_ws {
        path /{$CADDY_VMESS_PATH}*
        header Upgrade websocket
      }
      reverse_proxy @vmess_ws http://127.0.0.1:${toString ports.proxy.vmess} {
        header_up Host {host}
        header_up X-Real-IP {remote_host}
      }

      @subscription {
        path /subscription/*
      }
      reverse_proxy @subscription http://127.0.0.1:${toString ports.subscription} {
        header_up Host {host}
        header_up X-Real-IP {remote_host}
        header_up X-Forwarded-For {remote_host}
        header_up X-Forwarded-Proto {scheme}
      }
    '';

    virtualHosts.${domains.jm2epub}.extraConfig = ''
      reverse_proxy http://127.0.0.1:${toString ports.jm2epub}
    '';
  };

  services.onepassword-secrets.accounts.default.secrets = lib.mkIf cfg.enable {
    caddyVmessPath = {
      reference = "op://Development/Proxy/vmess/password";
      path = "/run/opnix/caddy-vmess-path";
      owner = "root";
      group = "root";
      mode = "0400";
      services = [ "caddy" ];
    };
  };

  systemd.services.caddy = lib.mkIf cfg.enable {
    serviceConfig.LoadCredential = [
      "vmessPath:${config.services.onepassword-secrets.accounts.default.secretPaths.caddyVmessPath}"
    ];
  };
}
