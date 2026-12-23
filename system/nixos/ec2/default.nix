{ host, modulesPath, modulesRoot, lib, pkgs, resolvePackages, ... }:

let
  packageModules = import ../packages.nix {
    inherit modulesRoot pkgs resolvePackages;
    packages = [
      "awscli2"
      "caddy"
      "podman"
      "tailscale"
    ];
  };
in
{
  imports = [
    ../default.nix
    (import (modulesRoot + "/system/nixos/swap.nix") { swapSize = 2048; })
  ] ++ packageModules ++ [
    "${modulesPath}/virtualisation/amazon-image.nix"
  ];

  ec2.efi = true;
  ec2.hvm = true;

  # Override the empty host name set with mkDefault by amazon-image.nix.
  networking.hostName = host;

  # The default and proxy security groups allow these ports only over IPv4.
  # Disable the dual-stack SSH rule and include SSH in the IPv4 rules below.
  services.openssh.openFirewall = false;
  networking.firewall = {
    enable = true;
    extraCommands = ''
      iptables -w -A nixos-fw -p tcp -m multiport --dports 22,80,443,2000:2999 -j nixos-fw-accept
      iptables -w -A nixos-fw -p udp -m multiport --dports 2000:2999,32768:60999 -j nixos-fw-accept
      iptables -w -A nixos-fw -p icmp -j nixos-fw-accept
    '';
  };

  ermengchao.sing-box = {
    enable = true;
    profile = "server";
  };

  time.timeZone = "Asia/Tokyo";

  nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";

  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
    autoResize = true;
  };
}
