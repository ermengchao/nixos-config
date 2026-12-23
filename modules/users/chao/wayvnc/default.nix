{ config, lib, pkgs, data, osConfig ? null, secretPaths, ... }:

let
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  cfg = config.services.wayvnc;
in
{
  config = lib.mkIf isLinux {
    assertions = [
      {
        assertion = osConfig != null;
        message = "The wayvnc module requires NixOS opnix secret paths via osConfig.";
      }
      {
        assertion = !(cfg.settings ? password);
        message = "Keep the wayvnc password in opnix, outside the Nix store.";
      }
    ];

    services.wayvnc = {
      enable = true;
      package = pkgs.callPackage ./package.nix {
        secretPath = secretPaths.wayvncPassword;
        publicConfig = "${config.xdg.configHome}/wayvnc/config";
      };
      # The source manages config only. Start after a wlroots session exists.
      autoStart = false;
      settings = {
        use_relative_paths = true;
        address = "0.0.0.0";
        port = data.ports.vnc;
        enable_auth = true;
        username = config.home.username;
        relax_encryption = true;
        allow_broken_crypto = true;
      };
    };
  };
}
