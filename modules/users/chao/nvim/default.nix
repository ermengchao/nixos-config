{ lib, pkgs, ... }:

{
  imports = [ ../catppuccin ];

  # The Lua configuration chooses Latte/Mocha itself.
  catppuccin.nvim.enable = false;

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    initLua = builtins.readFile ./files/init.lua;
    # Keep vim.pack for Lua plugins; provide executable tools through Nix.
    extraPackages = with pkgs; [
      git curl unzip gnumake stdenv.cc pkg-config
      fd ripgrep nodejs python3 tree-sitter xxd
      lua-language-server pyright rust-analyzer typescript-language-server
      stylua markdownlint-cli delve tinymist
    ];
  };

  # Link files individually so vim.pack can create/update its lockfile in the
  # writable config directory. Plugin installs and caches remain in XDG data.
  xdg.configFile = lib.listToAttrs (map (file: {
    name = "nvim/" + lib.removePrefix "${toString ./files}/" (toString file);
    value.source = file;
  }) (lib.filter (file: file != ./files/init.lua)
    (lib.filesystem.listFilesRecursive ./files)));
}
