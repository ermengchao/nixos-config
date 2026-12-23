{ lib, pkgs, ... }:

let
  platformConfig = if pkgs.stdenv.hostPlatform.isDarwin then ./darwin.json else ./linux.json;
in
{
  programs.fastfetch = {
    enable = true;
    settings = lib.recursiveUpdate
      (builtins.fromJSON (builtins.readFile ./base.json))
      (builtins.fromJSON (builtins.readFile platformConfig));
  };
}
