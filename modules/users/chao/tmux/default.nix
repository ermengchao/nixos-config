{ config, lib, pkgs, ... }:

let
  matryoshka = pkgs.tmuxPlugins.mkTmuxPlugin {
    pluginName = "matryoshka";
    version = "unstable-2865a59";
    src = pkgs.fetchFromGitHub {
      owner = "niqodea";
      repo = "tmux-matryoshka";
      rev = "2865a5913e0884b2bdd731b610e39d125c281979";
      hash = "sha256-r1p8soVcG+GFvacubr3R7eHqzaUwSfbvgvWFeYXntZQ=";
    };
    # Preserve the local counter integration used by appearance.conf.
    patches = [ ./matryoshka-counter.patch ];
    meta.license = lib.licenses.mit;
  };
  renderConfig = file:
    lib.replaceStrings [ "@configHome@" ] [ config.xdg.configHome ] (builtins.readFile file);
in
{
  imports = [ ../catppuccin ];
  catppuccin.tmux.enable = false;

  programs.tmux = {
    enable = true;
    prefix = "C-Space";
    terminal = "tmux-256color";
    baseIndex = 1;
    keyMode = "vi";
    mouse = true;
    plugins = with pkgs.tmuxPlugins; [
      open
      resurrect
      sensible
      yank
      vim-tmux-navigator
      extrakto
      {
        plugin = matryoshka;
        extraConfig = ''
          set -g @matryoshka_up_keybind 'F11'
          set -g @matryoshka_down_keybind 'F12'
          set -g @matryoshka_up_recursive_keybind 'F10'
          set -g @matryoshka_inactive_status_style 'bg=default,fg=#{@thm_fg}'
        '';
      }
    ];
    extraConfig = renderConfig ./files/copy-bindings.conf.in;
  };

  home.packages = with pkgs; [ sesh fzf fd zoxide python3 coreutils ];

  xdg.configFile = {
    # Place these settings after Home Manager's defaults and before the plugins.
    "tmux/tmux.conf".text = lib.mkOrder 750 (renderConfig ./files/tmux.conf.in);
    "tmux/appearance.conf".source = ./files/appearance.conf;
    "tmux/themes/catppuccin_latte.conf".source = ./files/themes/catppuccin_latte.conf;
    "tmux/themes/catppuccin_mocha.conf".source = ./files/themes/catppuccin_mocha.conf;
    "tmux/scripts/osc52-passthrough-copy" = {
      text = lib.replaceStrings [ "@base64@" "@tr@" ]
        [ "${pkgs.coreutils}/bin/base64" "${pkgs.coreutils}/bin/tr" ]
        (builtins.readFile ./files/scripts/osc52-passthrough-copy);
      executable = true;
    };
  };
}
