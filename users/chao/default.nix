{ pkgs, systemData, mkUser, osConfig ? null, ... }:

let
  username = builtins.baseNameOf ./.;

  # A module override selects a different directory. Use null to select just the package.
  packages = [
    "fish"
    { name = "openssh"; module = "ssh"; }
    "git"
    "eza"
    "bat"
    "bottom"
    "fastfetch"
    { name = "neovim"; module = "nvim"; }
    "tmux"
    "lazygit"
    "nh"
    "nix-tree"
    "rclone"
    { name = "podman"; module = "podman"; }
    "yazi"
    "fd"
    "fzf"
    "jq"
    "lsof"
    "ripgrep"
    "tlrc"
    "zoxide"
    "bun"
    "gh"
    "iperf3"
  ];
in
{
  imports = [ ((mkUser username).homeModule packages) ];

  # Each user's data and secret view belong to this Home Manager submodule.
  _module.args = {
    data = (import ./data { inherit systemData; }) // {
      os = if pkgs.stdenv.hostPlatform.isDarwin then "darwin" else "nixos";
    };
    secretPaths = osConfig.services.onepassword-secrets.accounts.default.userSecretPaths.${username} or { };
  };

  home.username = username;
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;
}
