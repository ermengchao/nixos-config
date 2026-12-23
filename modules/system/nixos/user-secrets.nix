{ username, references }:
{ config, lib, ... }:

let
  home = config.home-manager.users.${username};
  secrets = lib.optionalAttrs home.programs.posting.enable references.posting
    // lib.optionalAttrs home.services.wayvnc.enable references.wayvnc
    // lib.optionalAttrs home.programs.awscli.enable references.aws
    // lib.optionalAttrs (lib.attrByPath [ "ermengchao" "frp" "enable" ] false home) references.frp
    // lib.optionalAttrs (lib.attrByPath [ "ermengchao" "podman" "enable" ] false home) references.podman;

  rcloneSecrets = lib.mapAttrs (name: secret: {
    inherit name;
    inherit (secret) reference;
  }) references.rclone;

  registerSecrets = lib.mapAttrs (_: secret: {
    inherit (secret) reference;
    path = "/run/opnix/${username}/${secret.name}";
    owner = username;
    group = config.users.users.${username}.group;
    mode = "0400";
    # OpNix only notifies system units.
    services = [ ];
  });
in
{
  services.onepassword-secrets.accounts.default.userSecrets.${username} = lib.mkMerge [
    (registerSecrets secrets)
    (lib.mkIf home.programs.rclone.enable (registerSecrets rcloneSecrets))
  ];
}
