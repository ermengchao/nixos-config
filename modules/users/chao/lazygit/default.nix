{ config, lib, ... }:

{
  imports = [ ../catppuccin ];

  # Fish's LG_CONFIG_FILE layers the source config and its light/dark theme.
  catppuccin.lazygit.enable = false;
  programs.lazygit = {
    enable = true;
    enableBashIntegration = false;
    enableFishIntegration = false;
    enableNushellIntegration = false;
    enableZshIntegration = false;
  };

  # The native module sets this file's enable=false when settings is empty.
  # Override it with the original YAML rather than maintaining a second copy.
  home.file."${config.xdg.configHome}/lazygit/config.yml" = {
    enable = lib.mkForce true;
    source = lib.mkForce ./files/config.yml;
  };

  xdg.configFile = lib.listToAttrs (map (file: {
    name = "lazygit/" + baseNameOf file;
    value.source = file;
  }) (lib.filter (file: file != ./files/config.yml)
    (lib.filesystem.listFilesRecursive ./files)));
}
