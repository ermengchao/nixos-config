{ pkgs, ... }:

{
  imports = [
    ./common.nix
    ./apne.nix
    ./tailnet.nix
    ./orb.nix
  ];

  programs.ssh = {
    enable = true;
    package = pkgs.openssh;
    enableDefaultConfig = false;
  };
}
