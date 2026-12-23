{ config, lib, pkgs, data, ... }:

let
  credentialHelper = pkgs.writeShellScript "git-credential-1password-gh" (
    lib.replaceStrings
      [ "@op@" "@gh@" ]
      [ (lib.getExe pkgs._1password-cli) (lib.getExe pkgs.gh) ]
      (builtins.readFile ./credential-helper.sh)
  );
  githubCredential = {
    helper = [ "" "!${credentialHelper}" ];
  };
in
{
  imports = [ ../catppuccin ];

  # The checked-in theme collection supplies both light and dark delta features.
  catppuccin.delta.enable = false;

  home.packages = [ pkgs._1password-cli ];

  programs.git = {
    enable = true;
    lfs.enable = true;

    settings = {
      user = {
        name = data.fullname;
        email = data.email;
        useConfigOnly = true;
      };
      core = {
        autocrlf = "input";
        ignorecase = true;
        excludesfile = "${config.xdg.configHome}/git/ignore";
      };
      color.ui = "auto";
      init.defaultBranch = "main";
      pull.rebase = true;

      credential = {
        "https://github.com" = githubCredential;
        "https://gist.github.com" = githubCredential;
      };
    };

    includes = [ { path = "${config.xdg.configHome}/git/delta.gitconfig"; } ];
  };

  programs.delta.enable = true;

  xdg.configFile = {
    "git/ignore".source = ./ignore;
    "git/themes.gitconfig".source = ./themes.gitconfig;
    "git/delta.gitconfig".text = lib.generators.toGitINI {
      core.pager = "delta";
      interactive.diffFilter = "delta --color-only --paging=never";
      delta = {
        navigation = true;
        line-numbers = true;
        hyperlinks = true;
        side-by-side = true;
      };
      merge.conflictStyle = "zdiff3";
      include.path = "${config.xdg.configHome}/git/themes.gitconfig";
    };
  };
}
