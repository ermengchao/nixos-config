{ config, pkgs, ... }:

let
  codexHome = "${config.xdg.configHome}/codex";
in
{
  home.packages = [ pkgs.codex ];
  home.sessionVariables.CODEX_HOME = codexHome;

  home.file.".agents/skills".source = config.lib.file.mkOutOfStoreSymlink "${codexHome}/skills";
}
