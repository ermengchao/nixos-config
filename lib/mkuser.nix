{ configRoot }:
username:

let
  userDirectory = configRoot + "/users/${username}";
  systemConfig = userDirectory + "/system.nix";

  homeModule =
    packages:
    { modulesRoot, pkgs, resolvePackages, ... }:
    {
      imports = resolvePackages {
        inherit packages;
        findModule =
          name:
          let
            path = modulesRoot + "/users/${username}/${name}";
          in
          if builtins.pathExists (path + "/default.nix") then path else null;
        mkPackageModule = name: {
          home.packages = [ pkgs.${name} ];
        };
      };
    };
in
{
  inherit homeModule;

  systemModule =
    assert
      (builtins.pathExists (userDirectory + "/default.nix") && builtins.pathExists systemConfig)
      || throw "mkUser ${username}: expected users/${username}/{default,system}.nix.";
    {
      imports = [ systemConfig ];
      home-manager.users.${username}.imports = [ userDirectory ];
    };

  extend =
    { packages ? [ ], imports ? [ ] }:
    {
      home-manager.users.${username}.imports = [ (homeModule packages) ] ++ imports;
    };
}
