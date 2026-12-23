{ inputs, lib, pkgs, data, ... }:

let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  platformFiles = if isDarwin then ./files/darwin else ./files/nixos;
  configFiles = directory:
    lib.listToAttrs (map (file:
      let
        relativePath = lib.removePrefix "${toString directory}/" (toString file);
      in
      {
        name = "fish/" + lib.removeSuffix ".in" relativePath;
        value = if lib.hasSuffix ".in" relativePath then {
          text = lib.replaceStrings
            [ "@proxyHttpPort@" "@proxySocksPort@" ]
            [ (toString data.ports.proxy.http) (toString data.ports.proxy.socks) ]
            (builtins.readFile file);
        } else {
          source = file;
        };
      }) (lib.filesystem.listFilesRecursive directory));
in
{
  imports = [ ../catppuccin ];

  catppuccin = {
    enable = true;
    fish = {
      enable = true;
      flavor = "mocha";
    };
  };

  # Snapshot of chezmoi's fish files, with templates rendered per platform.
  xdg.configFile = configFiles ./files/common // configFiles platformFiles;

  programs.fish = {
    enable = true;
    generateCompletions = true;
    package = pkgs.fish;

    shellAliases = {
      posting = "posting --collection $XDG_CONFIG_HOME/posting/collections";
    } // (if isDarwin then {
      xcode = "open -a Xcode.app";
    } else {
      open = "xdg-open";
    });

    shellAbbrs = {
      "--help" = {
        expansion = "--help | bat -plhelp";
        position = "anywhere";
      };
      "-h" = {
        expansion = "-h | bat -plhelp";
        position = "anywhere";
      };
      conf = "chezmoi";
      f = "fastfetch";
      fzfp = "fzf --style full --preview 'fzf-preview.sh {}'";
    } // (if isDarwin then {
      keychain-add = "/usr/bin/ssh-add --apple-use-keychain";
    } else {
      sc = "systemctl";
      scu = "systemctl --user";
    });

    functions.fish_user_key_bindings = ''
      bind tab complete
      bind -M insert tab complete
      bind -M insert \cn _fzf_lsof
      bind -M insert ctrl-alt-r reload_appearance
    '';

    shellInit = lib.optionalString isDarwin ''
      if type -q brew
        brew shellenv fish | source
      end
    '';

    interactiveShellInit = ''
      if type -q fzf
        fzf --fish | source
      end

      if type -q mise
        mise activate fish | source
      end

      if type -q op; and test -r "$XDG_CONFIG_HOME/op/plugins.sh"
        source "$XDG_CONFIG_HOME/op/plugins.sh" > /dev/null
      end

      if type -q zoxide
        zoxide init fish --cmd cd | source
      end

      # Fisher's post-install setup becomes first-run Tide initialization.
      if type -q tide; and not set -q tide_left_prompt_items[1]
        tide configure --auto \
          --style=Rainbow \
          --prompt_colors='True color' \
          --show_time=No \
          --rainbow_prompt_separators=Round \
          --powerline_prompt_heads=Round \
          --powerline_prompt_tails=Round \
          --powerline_prompt_style='Two lines, character' \
          --prompt_connection=Disconnected \
          --powerline_right_prompt_frame=No \
          --prompt_spacing=Sparse \
          --icons='Many icons' \
          --transient=Yes > /dev/null
        __apply_appearance
      end
    '';

    plugins = [
      { name = "fzf-fish"; src = pkgs.fishPlugins.fzf-fish.src; }
      { name = "tide"; src = pkgs.fishPlugins.tide.src; }
    ];
  };
}
