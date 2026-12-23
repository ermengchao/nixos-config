{ config, lib, pkgs, osConfig ? null, secretPaths, ... }:

let
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  refs = import ./secret-references.nix;
  launcher = pkgs.writeShellScript "rclone-with-secrets" (
    lib.replaceStrings
      [ "@rclone@" "@defaultConfig@" "@mkdir@" "@dirname@" "@credentials@" ]
      [ (lib.getExe pkgs.rclone) (lib.escapeShellArg "${config.xdg.configHome}/rclone/rclone.conf")
        "${pkgs.coreutils}/bin/mkdir" "${pkgs.coreutils}/bin/dirname"
        (if isLinux then
          lib.concatMapStringsSep "\n" (name:
            let entry = refs.${name}; in ''
              ${entry.variable}=$(< ${lib.escapeShellArg secretPaths.${name}})
              : "''${${entry.variable}:?rclone credential ${name} is empty}"
              export ${entry.variable}
            ''
          ) (builtins.attrNames refs)
          + "\n" + ''
            exec ${lib.getExe pkgs.rclone} "$@"
          ''
        else
          lib.concatMapStringsSep "\n" (name:
            let entry = refs.${name}; in
            "export ${entry.variable}=${lib.escapeShellArg entry.reference}"
          ) (builtins.attrNames refs)
          + "\n" + ''
            exec ${lib.getExe pkgs._1password-cli} run --no-masking -- ${lib.getExe pkgs.rclone} "$@"
          '')
      ]
      (builtins.readFile ./launcher.sh)
  );
  package = pkgs.symlinkJoin {
    name = "rclone-with-secrets";
    paths = [ pkgs.rclone ];
    postBuild = ''
      rm "$out/bin/rclone"
      ln -s ${launcher} "$out/bin/rclone"
    '';
    meta.mainProgram = "rclone";
    passthru = { inherit launcher; unwrapped = pkgs.rclone; };
  };
in
{
  assertions = [ {
    assertion = !isLinux || osConfig != null;
    message = "The rclone Linux module requires NixOS opnix secret paths via osConfig.";
  } ];

  programs.rclone = {
    enable = true;
    inherit package;
    # Keep remotes out of the automatic config writer: iCloud writes session
    # state back to this mutable file. The wrapper provides remote settings
    # through rclone's native RCLONE_CONFIG_<REMOTE>_<OPTION> environment API.
  };
}
