{ systemData }:

let
  merge =
    base: override:
    base
    // builtins.mapAttrs (
      name: value:
      if builtins.isAttrs (base.${name} or null) && builtins.isAttrs value then
        merge base.${name} value
      else
        value
    ) override;
in
merge systemData {
  fullname = "ermengchao";
  email = "zhangchao050530@gmail.com";
  tailnet = "taileee60e.ts.net";

  authorizedKeys = import ./authorizedKeys.nix;
  domains = { };
  ports = import ./ports.nix;

  paths.media = "/Volumes/HDD/Media";
}
