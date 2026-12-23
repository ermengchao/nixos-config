{ lib, pkgs, ... }:

let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  configFiles = lib.listToAttrs (map (file:
    let
      relativePath = lib.removePrefix "${toString ./files}/" (toString file);
    in
    {
      name = "ghostty/" + lib.removeSuffix ".in" relativePath;
      value = if lib.hasSuffix ".in" relativePath then {
        text = lib.replaceStrings
          [ "@platform@" "@macosKeybindings@" ]
          [ (if isDarwin then "darwin" else "linux")
            (lib.optionalString isDarwin "config-file = macos.ghostty")
          ]
          (builtins.readFile file);
      } else {
        source = file;
      };
    }) (lib.filesystem.listFilesRecursive ./files));
in
{
  imports = [ ../catppuccin ];

  # Keep the source's light/dark pair instead of a single generated theme.
  catppuccin.ghostty.enable = false;

  programs.ghostty = {
    enable = true;
    # The pinned nixpkgs package is Linux-only; macOS uses the existing app.
    package = if isDarwin then null else pkgs.ghostty;
    systemd.enable = false;
    installBatSyntax = false;
    # Ghostty injects its fish integration through shell-integration = fish.
    enableBashIntegration = false;
    enableFishIntegration = false;
    enableZshIntegration = false;
  };

  xdg.configFile = configFiles;
}
