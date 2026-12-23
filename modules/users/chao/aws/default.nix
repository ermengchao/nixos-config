{ config, lib, pkgs, osConfig ? null, secretPaths, ... }:

let
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  refs = import ./secret-references.nix;
  sources = if isLinux then secretPaths else refs;
  credentialProcess = pkgs.writeShellScript "aws-opnix-credentials" ''
    exec ${pkgs.python3}/bin/python ${./credential-process.py} \
      ${lib.optionalString (!isLinux) "--op ${lib.getExe pkgs._1password-cli}"} \
      ${lib.escapeShellArg sources.awsAccessKeyId} \
      ${lib.escapeShellArg sources.awsSecretAccessKey}
  '';
in
{
  assertions = [ {
    assertion = !isLinux || osConfig != null;
    message = "The AWS Linux module requires NixOS opnix secret paths via osConfig.";
  } ];

  programs.awscli = {
    enable = true;
    settings.default.region = "ap-northeast-1";
    credentials.default.credential_process = "${credentialProcess}";
  };

  # Match chezmoi and the existing Fish AWS_* environment variables.
  home.file."${config.home.homeDirectory}/.aws/config".target =
    "${config.xdg.configHome}/aws/config";
  home.file."${config.home.homeDirectory}/.aws/credentials".target =
    "${config.xdg.configHome}/aws/credentials";

  home.sessionVariables = {
    AWS_CONFIG_FILE = "${config.xdg.configHome}/aws/config";
    AWS_SHARED_CREDENTIALS_FILE = "${config.xdg.configHome}/aws/credentials";
  };

  # The shared Fish module sources old 1Password shell-plugin aliases first.
  # On NixOS, let the native CLI use credential_process and opnix instead.
  programs.fish.interactiveShellInit = lib.mkIf isLinux (lib.mkAfter ''
    if functions -q aws
      if functions aws | string match --quiet '*op plugin run -- aws*'
        functions --erase aws
      end
    end
  '');
}
