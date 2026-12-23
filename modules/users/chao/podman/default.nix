{ config, lib, pkgs, data, osConfig ? null, secretPaths, ... }:

let
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  cfg = config.ermengchao.podman;
  configHome = config.xdg.configHome;
  dataHome = config.xdg.dataHome;
  home = config.home.homeDirectory;
  secretEnvironment = {
    transmission.PASS = secretPaths.podmanPassword;
    syncclipboard-server.SYNCCLIPBOARD_PASSWORD = secretPaths.podmanPassword;
    jm2epub.JM2EPUB_API_KEY = secretPaths.podmanJm2epubApiKey;
    movie_pilot = {
      SUPERUSER_PASSWORD = secretPaths.podmanPassword;
      COOKIECLOUD_KEY = secretPaths.podmanCookieCloudKey;
      COOKIECLOUD_PASSWORD = secretPaths.podmanCookieCloudPassword;
      GITHUB_TOKEN = secretPaths.podmanGithubToken;
    };
  };
  containers = import ./containers.nix {
    inherit config data osConfig;
    inherit (cfg) mediaDirectory ollamaBaseUrl;
  };
  withDefaults = name: container: lib.recursiveUpdate {
    autoStart = lib.mkDefault false;
    autoUpdate = lib.mkDefault "registry";
    extraConfig.Service = {
      Restart = lib.mkDefault "on-failure";
      TimeoutStopSec = lib.mkDefault 90;
    };
  } (lib.recursiveUpdate container (lib.optionalAttrs (secretEnvironment ? ${name}) (
    let
      manifest = pkgs.writeText "podman-${name}-secret-paths.json"
        (builtins.toJSON secretEnvironment.${name});
      runtimeFile = "%t/podman-secrets/${name}.env";
    in {
      environmentFile = [ runtimeFile ];
      extraConfig.Service = {
        ExecStartPre = "${pkgs.python3}/bin/python ${./render-env.py} ${manifest} ${runtimeFile}";
        ExecStopPost = "-${pkgs.coreutils}/bin/rm -f ${runtimeFile}";
      };
    }
  )));
  stateDirectories = map (p: "${dataHome}/${p}") [
    "auto_bangumi" "open-webui" "syncclipboard-server"
  ] ++ map (p: "${configHome}/${p}") [
    "asf" "auto_bangumi" "movie-pilot" "qbittorrent/qBittorrent/BT_backup" "transmission/torrents"
  ] ++ [ "${home}/.ollama/models" ];
in
{
  options.ermengchao.podman = {
    enable = lib.mkEnableOption "the migrated user Podman containers" // {
      default = isLinux && osConfig != null && (osConfig.virtualisation.podman.enable or false);
    };
    mediaDirectory = lib.mkOption {
      type = lib.types.str;
      default = data.paths.media;
      description = "Existing host media mount; no media directories are created automatically.";
    };
    ollamaBaseUrl = lib.mkOption {
      type = lib.types.str;
      default = "http://host.orb.internal:11434";
      description = "Ollama endpoint from the source setup; override for each host as needed.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [ {
      assertion = isLinux;
      message = "The migrated Podman containers require Linux.";
    } {
      assertion = osConfig != null;
      message = "The Podman user containers require NixOS opnix secret paths via osConfig.";
    } ];

    services.podman = {
      enable = true;
      autoUpdate.enable = false;
      containers = lib.mapAttrs withDefaults containers;
    };

    xdg.configFile."auto_bangumi/entry-host.sh" = {
      source = ./entry-host.sh;
      executable = true;
    };

    home.activation.podmanDirectories = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${pkgs.coreutils}/bin/mkdir -p ${lib.escapeShellArgs stateDirectories}
    '';
  };
}
