{ config, lib, pkgs, ... }:

let
  cfg = config.programs.pi-coding-agent;
in
{
  programs.pi-coding-agent = {
    enable = true;
    configDir = "${config.xdg.configHome}/pi";

    # Pi updates preferences and its package list interactively.
    mutableSettings = true;
    settings = builtins.fromJSON (builtins.readFile ./settings.json);
    keybindings = builtins.fromJSON (builtins.readFile ./keybindings.json);

    # Pi installs packages with Bun; pi-rtk-optimizer invokes the RTK binary.
    extraPackages = [ pkgs.nodejs pkgs.bun pkgs.rtk ];
  };

  home.activation = {
    # The native settings merger preserves undeclared packages. Retire the old
    # Vim extension so it is not loaded alongside its pi-vim-editor replacement.
    piRemoveLegacyVimmode = lib.hm.dag.entryAfter [ "piCodingAgentMutableSettings" ] (
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "json";
        empty = "{}";
        mode = "600";
        path = "${cfg.configDir}/settings.json";
        staticSettings = ./settings.json;
        jqOperation = ''
          $dynamic
          | if .packages != null then
              .packages |= map(select(
                (if type == "string" then . else .source end)
                | test("^npm:pi-vimmode(@.*)?$") | not
              ))
            else . end
        '';
      }
    );

    # /zentui saves UI changes here, so keep this file outside the Nix store.
    piZentuiSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] (
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "json";
        empty = "{}";
        mode = "600";
        path = "${cfg.configDir}/zentui.json";
        staticSettings = ./zentui.json;
        jqOperation = "$dynamic * $static";
      }
    );
  };
}
