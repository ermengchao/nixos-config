{ username, authorizedKeys ? [ ] }:
{ lib, pkgs, ... }:

{
  users.users.${username} = {
    isNormalUser = lib.mkDefault false;
    isSystemUser = lib.mkDefault true;
    group = lib.mkDefault "users";
    createHome = lib.mkDefault true;
    home = lib.mkDefault "/home/${username}";
    homeMode = lib.mkDefault "700";
    extraGroups = lib.mkDefault [ "wheel" ];

    autoSubUidGidRange = lib.mkDefault true;
    linger = lib.mkDefault true;

    shell = pkgs.fish;
    openssh.authorizedKeys.keys = authorizedKeys;
  };

  programs.fish.enable = true;
}
