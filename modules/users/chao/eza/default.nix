{ ... }:

{
  imports = [ ../catppuccin ];
  catppuccin.eza.enable = false;

  programs.eza = {
    enable = true;
    enableFishIntegration = true;

    git = true;
    extraOptions = [
      "--header"
      "--hyperlink=auto"
    ];
  };

  xdg.configFile = {
    "eza/catppuccin-latte/theme.yml".source = ./catppuccin-latte/theme.yml;
    "eza/catppuccin-mocha/theme.yml".source = ./catppuccin-mocha/theme.yml;
  };
}
