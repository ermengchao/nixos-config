{ ... }:

{
  imports = [ ../catppuccin ];
  catppuccin.bottom.enable = false;

  programs.bottom.enable = true;

  xdg.configFile = {
    "bottom/catppuccin-latte.toml".source = ./catppuccin-latte.toml;
    "bottom/catppuccin-mocha.toml".source = ./catppuccin-mocha.toml;
  };
}
