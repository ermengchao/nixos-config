{ lib, pkgs, osConfig ? null, secretPaths, ... }:

let
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  refs = import ./secret-references.nix;
  postingWithSecrets = pkgs.writeShellScript "posting-with-secrets" (
    ''
      set -euo pipefail

      # These operations do not need request credentials.
      for argument in "$@"; do
        case "$argument" in
          --help|-h) exec ${lib.getExe pkgs.posting} "$@" ;;
        esac
      done
      case "''${1:-}" in
        locate|import|sponsors)
          exec ${lib.getExe pkgs.posting} "$@"
          ;;
      esac
    ''
    + (if isLinux then ''
      NOTION_FINANCE_TRACKER_DATA_SOURCE=$(< ${lib.escapeShellArg secretPaths.postingNotionDataSource})
      NOTION_FINANCE_TRACKER_ACCESS_TOKEN=$(< ${lib.escapeShellArg secretPaths.postingNotionAccessToken})
      : "''${NOTION_FINANCE_TRACKER_DATA_SOURCE:?Posting datasource secret is empty}"
      : "''${NOTION_FINANCE_TRACKER_ACCESS_TOKEN:?Posting access token secret is empty}"
      export NOTION_FINANCE_TRACKER_DATA_SOURCE NOTION_FINANCE_TRACKER_ACCESS_TOKEN
      exec ${lib.getExe pkgs.posting} "$@"
    '' else ''
      export NOTION_FINANCE_TRACKER_DATA_SOURCE=${lib.escapeShellArg refs.postingNotionDataSource.reference}
      export NOTION_FINANCE_TRACKER_ACCESS_TOKEN=${lib.escapeShellArg refs.postingNotionAccessToken.reference}
      exec ${lib.getExe pkgs._1password-cli} run --no-masking -- ${lib.getExe pkgs.posting} "$@"
    '')
  );
  postingPackage = pkgs.symlinkJoin {
    name = "posting-with-secrets";
    paths = [ pkgs.posting ];
    postBuild = ''
      rm "$out/bin/posting"
      ln -s ${postingWithSecrets} "$out/bin/posting"
    '';
    meta.mainProgram = "posting";
  };
in
{
  assertions = [ {
    assertion = !isLinux || osConfig != null;
    message = "The Posting Linux module requires NixOS opnix secret paths via osConfig.";
  } ];

  programs.posting = {
    enable = true;
    package = postingPackage;
    settings = {
      use_host_environment = true;
      animation = "full";
      focus = {
        on_startup = "url";
        on_response = "body";
      };
      command_palette.theme_preview = true;
    };
  };

  xdg.configFile."posting/collections/query_finance-tracker_datasource.posting.yaml".source =
    ./collections/query_finance-tracker_datasource.posting.yaml;
}
