{ config, lib, pkgs, ... }:

let
  ya = lib.getExe' config.programs.yazi.package "ya";
  installFlavors = pkgs.writeShellApplication {
    name = "install-yazi-flavors";
    runtimeInputs = [ pkgs.gawk pkgs.git ];
    text = builtins.readFile ./install-flavors.sh;
  };
in

{
  imports = [ ../catppuccin ];
  catppuccin.yazi.enable = false;

  programs.yazi = {
    enable = true;
    enableFishIntegration = true;
    shellWrapperName = "y";

    settings = import ./settings.nix;
    keymap = import ./keymap.nix {
      inherit lib;
      inherit (pkgs.stdenv.hostPlatform) isDarwin;
    };
    theme = import ./theme.nix;
    initLua = ./init.lua;

    plugins = {
      inherit (pkgs.yaziPlugins) smart-enter smart-paste mount smart-filter piper;
      git = {
        package = pkgs.yaziPlugins.git;
        setup = true;
        settings.order = 1500;
      };
    };

    flavors = lib.optionalAttrs (!pkgs.stdenv.hostPlatform.isLinux) {
      catppuccin-latte = ./flavors/catppuccin-latte.yazi;
      catppuccin-mocha = ./flavors/catppuccin-mocha.yazi;
    };

    extraPackages = with pkgs; [
      bat
      git
      glow
      sqlite
      mediainfo
      exiftool
    ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      wl-clipboard
      xdg-utils
      udisks2
      util-linux
    ];
  };

  home.activation.yaziFlavors = lib.mkIf (pkgs.stdenv.hostPlatform.isLinux && config.programs.yazi.enable) (
    lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run ${lib.getExe' pkgs.coreutils "env"} \
        YAZI_CONFIG_HOME=${lib.escapeShellArg "${config.xdg.configHome}/yazi"} \
        ${lib.getExe installFlavors} ${ya}
    ''
  );
}
