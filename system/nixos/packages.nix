{ modulesRoot, pkgs, packages, resolvePackages }:

resolvePackages {
  inherit packages;
  findModule =
    name:
    let
      path = modulesRoot + "/system/nixos/${name}.nix";
    in
    if builtins.pathExists path then path else null;
  mkPackageModule = name: {
    environment.systemPackages = [ pkgs.${name} ];
  };
}
