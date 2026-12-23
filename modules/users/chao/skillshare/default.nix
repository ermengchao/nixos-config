{ config, lib, pkgs, ... }:

let
  inherit (config.xdg) configHome;
  skillshareDir = "${configHome}/skillshare";
  targetNames = [ "codex" "pi" ];
  targetDirs = map (name: "${configHome}/${name}") targetNames;
  settings = (pkgs.formats.yaml { }).generate "skillshare-config.yaml" {
    follow_source_links = true;
    sources = {
      skills = "${skillshareDir}/skills";
      agents = "${skillshareDir}/agents";
    };
    mode = "merge";
    targets = lib.genAttrs targetNames (name: {
      skills.path = "${configHome}/${name}/skills";
    });
    ignore = [ ".DS_Store" ".git/" "__pycache__/" ];
    audit.block_threshold = "CRITICAL";
    extras = [
      {
        name = "instructions";
        file = "AGENTS.md";
        targets = map (path: { inherit path; mode = "merge"; }) targetDirs;
      }
    ];
  };
in
{
  home.packages = [ pkgs.skillshare ];

  xdg.configFile = {
    "skillshare/config.yaml".source = settings;
    "skillshare/skills" = {
      source = ./skills;
      recursive = true;
    };
    "skillshare/extras/instructions/AGENTS.md".source = ./extras/instructions/AGENTS.md;
  } // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    "skillshare/skills/surge".source =
      config.lib.file.mkOutOfStoreSymlink "/Applications/Surge.app/Contents/Resources/Skills/surge";
  };
}
