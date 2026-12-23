{ modulesRoot, pkgs, resolvePackages, mkUser, ... }:

let
  packageModules = import ../packages.nix {
    inherit modulesRoot pkgs resolvePackages;
    packages = [
      "podman"
      "tailscale"
    ];
  };
in
{
  imports = [
    ../default.nix
    ((mkUser "chao").extend {
      packages = [
        { name = "awscli2"; module = "aws"; }
        "posting"
        "codex"
        { name = "pi-coding-agent"; module = "pi"; }
        "skillshare"
        "imagemagick"
        "ghostty"
      ];
    })
  ] ++ packageModules;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.networkmanager.enable = true;
}
