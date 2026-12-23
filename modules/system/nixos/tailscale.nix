{ config, lib, ... }:

{
  services.tailscale.enable = true;

  systemd.services.tailscaled = lib.mkIf config.services.tailscale.enable {
    environment = config.networking.proxy.envVars;
  };
}
