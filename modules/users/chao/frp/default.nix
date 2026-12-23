{ config, lib, pkgs, data, osConfig ? null, secretPaths, ... }:

let
  cfg = config.ermengchao.frp;
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  configDirectory = "${config.xdg.configHome}/frp";
  format = pkgs.formats.toml { };
  auth = {
    method = "token";
    tokenSource = {
      type = "file";
      file.path = secretPaths.frpToken;
    };
  };
  clientSettings = lib.recursiveUpdate {
    serverAddr = "iptv.app.er-meng.com";
    serverPort = data.ports.frp.server;
    log = { to = "console"; level = "info"; };
    inherit auth;
    proxies = [ {
      name = "iptv";
      type = "tcp";
      localIP = "127.0.0.1";
      localPort = data.ports.rtp2httpd;
      remotePort = data.ports.frp.iptv;
    } ];
  } cfg.clientSettings;
  serverSettings = lib.recursiveUpdate {
    bindAddr = "0.0.0.0";
    bindPort = data.ports.frp.server;
    log = { to = "console"; level = "info"; };
    vhostHTTPPort = 80;
    vhostHTTPSPort = 443;
    enablePrometheus = true;
    webServer = {
      addr = "0.0.0.0";
      port = data.ports.frp.web_server;
      user = config.home.username;
      tls = {
        certFile = "${configDirectory}/server.crt";
        keyFile = "${configDirectory}/server.key";
      };
    };
    inherit auth;
  } cfg.serverSettings;
  configs = {
    client = format.generate "frpc.toml" clientSettings;
    server = format.generate "frps.toml" serverSettings;
  };
  launcher = role: pkgs.writeShellScript "frp-${role}-with-secrets" (
    lib.replaceStrings
      [ "@executable@" "@role@" "@config@" "@passwordFile@" "@python@" "@renderer@" "@mktemp@" "@rm@" ]
      [ "${cfg.package}/bin/${if role == "client" then "frpc" else "frps"}"
        role (lib.escapeShellArg "${configs.${role}}")
        (lib.escapeShellArg secretPaths.frpDashboardPassword)
        "${pkgs.python3}/bin/python" (lib.escapeShellArg "${./render-server.py}")
        "${pkgs.coreutils}/bin/mktemp" "${pkgs.coreutils}/bin/rm"
      ]
      (builtins.readFile ./launcher.sh)
  );
  launchers = lib.genAttrs [ "client" "server" ] launcher;
  package = pkgs.symlinkJoin {
    name = "frp-with-secrets";
    paths = [ cfg.package ];
    postBuild = ''
      rm "$out/bin/frpc" "$out/bin/frps"
      ln -s ${launchers.client} "$out/bin/frpc"
      ln -s ${launchers.server} "$out/bin/frps"
    '';
  };
in
{
  options.ermengchao.frp = {
    enable = lib.mkEnableOption "chezmoi's frp configurations with opnix secrets" // {
      default = isLinux;
    };
    package = lib.mkPackageOption pkgs "frp" { };
    autoStartClient = lib.mkEnableOption "starting the frp client on login";
    autoStartServer = lib.mkEnableOption "starting the frp server on login";
    clientSettings = lib.mkOption {
      type = format.type;
      default = { };
      description = "Overrides for public frpc settings; never put secrets here.";
    };
    serverSettings = lib.mkOption {
      type = format.type;
      default = { };
      description = "Overrides for public frps settings; the launcher inserts the password at runtime.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [ {
      assertion = isLinux && osConfig != null;
      message = "The frp module requires NixOS opnix secret paths via osConfig.";
    } {
      assertion = lib.versionAtLeast cfg.package.version "0.64.0";
      message = "frp tokenSource requires frp >= 0.64.0.";
    } {
      assertion = !(clientSettings.auth ? token) && !(serverSettings.auth ? token)
        && !(serverSettings.webServer ? password);
      message = "Keep frp tokens and the dashboard password in opnix, outside the Nix store.";
    } ];

    home.packages = [ package ];
    xdg.configFile."frp/frpc.toml".source = configs.client;
    xdg.configFile."frp/frps.toml".source = configs.server;

    systemd.user.services = lib.mapAttrs' (role: executable:
      lib.nameValuePair executable {
        Unit.Description = "frp ${role} with opnix secrets";
        Service = {
          ExecStart = "${launchers.${role}}";
          Restart = "on-failure";
          RestartSec = "15s";
        };
        Install.WantedBy = lib.optional
          (if role == "client" then cfg.autoStartClient else cfg.autoStartServer)
          "default.target";
      }
    ) { client = "frpc"; server = "frps"; };
  };
}
