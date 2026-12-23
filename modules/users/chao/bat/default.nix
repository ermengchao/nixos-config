{ ... }:

{
  imports = [ ../catppuccin ];

  catppuccin.bat.enable = false;

  programs.bat = {
    enable = true;
    config = {
      theme = "auto";
      theme-light = "Catppuccin Latte";
      theme-dark = "Catppuccin Mocha";
      style = "numbers,changes,header";
      decorations = "always";
      color = "always";
    };
    themes = {
      "Catppuccin Latte" = {
        src = ./themes;
        file = "catppuccin-Latte.tmTheme";
      };
      "Catppuccin Mocha" = {
        src = ./themes;
        file = "catppuccin-mocha.tmTheme";
      };
    };
  };
}
