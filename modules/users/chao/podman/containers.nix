{ config, data, osConfig, mediaDirectory, ollamaBaseUrl }:

let
  configHome = config.xdg.configHome;
  dataHome = config.xdg.dataHome;
  home = config.home.homeDirectory;
  username = config.home.username;
  ports = data.ports;
  timezone = osConfig.time.timeZone;
  publish = host: container: [
    "0.0.0.0:${toString host}:${toString container}"
    "[::]:${toString host}:${toString container}"
  ];
in
{
  asf = {
    image = "docker.io/justarchi/archisteamfarm";
    description = "ArchiSteamFarm";
    userNS = "keep-id";
    environment.ASF_UID = "%U";
    ports = publish ports.asf 1242;
    volumes = [ "${configHome}/asf:/app/config:Z" ];
    extraConfig = {
      Unit = {
        Documentation = "https://github.com/JustArchiNET/ArchiSteamFarm";
        Wants = "network-online.target";
        After = "network-online.target";
        ConditionPathExists = "${configHome}/asf/IPC.config";
      };
      Service = { RestartSec = 10; TimeoutStartSec = 900; };
    };
  };

  auto_bangumi = {
    image = "ghcr.io/estrellaxd/auto_bangumi:latest";
    description = "Auto Bangumi Container";
    userNS = "keep-id";
    entrypoint = "/entry-host.sh";
    environment = { TZ = timezone; UMASK = "022"; };
    network = "bridge";
    ports = publish ports.auto_bangumi ports.auto_bangumi;
    volumes = [
      "${configHome}/auto_bangumi/entry-host.sh:/entry-host.sh:ro"
      "${configHome}/auto_bangumi:/app/config"
      "${dataHome}/auto_bangumi:/app/data"
    ];
    extraConfig = {
      Unit.ConditionPathExists = "${configHome}/auto_bangumi/entry-host.sh";
      Quadlet.DefaultDependencies = false;
    };
  };

  movie_pilot = {
    image = "ghcr.io/jxxghp/moviepilot:latest";
    description = "Movie Pilot Container";
    environment = {
      NGINX_PORT = ports.movie_pilot.nginx_port;
      PORT = ports.movie_pilot.port;
      TZ = timezone;
      UMASK = "022";
      START_NOGOSU = "true";
      SUPERUSER = username;
      COOKIECLOUD_ENABLE_LOCAL = "True";
      DATA_CLEANUP_ENABLE = "True";
    };
    network = "bridge";
    ports = publish ports.movie_pilot.nginx_port ports.movie_pilot.nginx_port
      ++ publish ports.movie_pilot.port ports.movie_pilot.port;
    volumes = [
      "${configHome}/movie-pilot:/config"
      "${mediaDirectory}:/media"
      "${configHome}/qbittorrent/qBittorrent/BT_backup:/torrents/qbittorrent"
      "${configHome}/transmission/torrents:/torrents/transmission"
    ];
    extraConfig = {
      Unit = {
        Requires = [ "podman-qbittorrent.service" "podman-transmission.service" ];
        After = [ "podman-qbittorrent.service" "podman-transmission.service" ];
        ConditionPathIsDirectory = mediaDirectory;
      };
      Container.GroupAdd = "keep-groups";
      Quadlet.DefaultDependencies = false;
    };
  };

  qbittorrent = {
    image = "lscr.io/linuxserver/qbittorrent:latest";
    description = "qBittorrent Container";
    userNS = "keep-id";
    environment = {
      TZ = timezone;
      WEBUI_PORT = ports.qbittorrent.webui;
      TORRENTING_PORT = ports.qbittorrent.session;
    };
    network = "bridge";
    ports = publish ports.qbittorrent.webui ports.qbittorrent.webui
      ++ publish ports.qbittorrent.session ports.qbittorrent.session
      ++ publish ports.qbittorrent.session "${toString ports.qbittorrent.session}/udp";
    volumes = [
      "${configHome}/qbittorrent:/config"
      "${mediaDirectory}/downloads/qbittorrent:/downloads"
    ];
    extraConfig = {
      Unit = {
        ConditionPathExists = "${configHome}/qbittorrent/qBittorrent/qBittorrent.conf";
        ConditionPathIsDirectory = "${mediaDirectory}/downloads/qbittorrent";
      };
      Quadlet.DefaultDependencies = false;
    };
  };

  transmission = {
    image = "lscr.io/linuxserver/transmission:latest";
    description = "Transmission Container";
    userNS = "keep-id";
    environment = {
      UMASK = "022";
      USER = username;
      TZ = timezone;
      PEERPORT = ports.transmission.peer;
    };
    network = "bridge";
    ports = publish ports.transmission.rpc ports.transmission.rpc
      ++ publish ports.transmission.peer ports.transmission.peer
      ++ publish ports.transmission.peer "${toString ports.transmission.peer}/udp";
    volumes = [
      "${configHome}/transmission:/config"
      "${mediaDirectory}/downloads/transmission:/downloads"
    ];
    extraConfig = {
      Unit = {
        ConditionPathExists = "${configHome}/transmission/settings.json";
        ConditionPathIsDirectory = "${mediaDirectory}/downloads/transmission";
      };
      Quadlet.DefaultDependencies = false;
    };
  };

  rtp2httpd = {
    image = "ghcr.io/stackia/rtp2httpd:latest";
    description = "rtp2httpd";
    addCapabilities = [ "NET_ADMIN" ];
    network = "host";
    volumes = [ "${configHome}/rtp2httpd/rtp2httpd.conf:/usr/local/etc/rtp2httpd.conf:ro" ];
    extraConfig = {
      Unit.ConditionPathExists = "${configHome}/rtp2httpd/rtp2httpd.conf";
      Quadlet.DefaultDependencies = false;
    };
  };

  jm2epub = {
    image = "ghcr.io/ermengchao/jm2epub";
    description = "JM2Epub Container";
    environment.PORT = ports.jm2epub;
    network = "bridge";
    ports = publish ports.jm2epub ports.jm2epub;
  };

  open-webui = {
    image = "ghcr.io/open-webui/open-webui:main";
    description = "Open WebUI Container";
    environment.OLLAMA_BASE_URL = ollamaBaseUrl;
    network = "bridge";
    ports = publish ports.open_webui 8080;
    volumes = [
      "${dataHome}/open-webui:/app/backend/data"
      "${home}/.ollama/models:/root/.ollama/models"
    ];
  };

  syncclipboard-server = {
    image = "docker.io/jericx/syncclipboard-server:latest";
    description = "Cross-platform clipboard syncing, history management tool";
    environment.SYNCCLIPBOARD_USERNAME = username;
    network = "bridge";
    ports = publish ports.syncclipboard_server 5033;
    volumes = [ "${dataHome}/syncclipboard-server:/app/data" ];
  };

  yacd = {
    image = "docker.io/haishanh/yacd:latest";
    description = "YACD Web Interface for Mihomo";
    network = "bridge";
    ports = publish ports.yacd 80;
    extraConfig.Unit.After = "network.target";
  };
}
