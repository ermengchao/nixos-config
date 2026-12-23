{ lib, pkgs, inputs, host, modulesRoot, resolvePackages, ... }:

let
  hardwareConfig = ./. + "/${host}/hardware-configuration.nix";

  packageModules = import ./packages.nix {
    inherit modulesRoot pkgs resolvePackages;
    packages = [ "git" "vim" ];
  };
in
{
  imports = [
    inputs.disko.nixosModules.disko
    (modulesRoot + "/system/nixos/ssh.nix")
    (modulesRoot + "/system/nixos/sing-box.nix")
  ] ++ lib.optional (builtins.pathExists hardwareConfig) hardwareConfig ++ packageModules;

  networking.hostName = lib.mkDefault host;

  system.stateVersion = "26.05";

  time.timeZone = lib.mkDefault "Asia/Shanghai";

  security.loginDefs.settings = {
    UID_MIN = 501;
    SYS_UID_MAX = 500;
  };

  nix.settings = {
    auto-optimise-store = true;
    trusted-users = [
      "root"
    ];
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;

  i18n.defaultLocale = "en_US.UTF-8";
  console = {
    keyMap = "us";
  };

  # Use remote machines to build localhost
  # nix.distributedBuilds = true;
  # nix.buildMachines = [
  #   {
  #     hostName = "builder.example.com";
  #     sshUser = "chao";
  #     system = "aarch64-linux";
  #     maxJobs = 4;
  #     speedFactor = 2;
  #     supportedFeatures = [ "nixos-test" "benchmark" "big-parallel" "kvm" ];
  #   }
  # ];

  # Enable the X11 windowing system.
  # services.xserver.enable = true;

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # services.pipewire = {
  #   enable = true;
  #   pulse.enable = true;
  # };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };
}
