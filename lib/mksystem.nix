{
  nixpkgs,
  inputs,
  overlays ? [ ],
  configRoot ? ../.,
}:

host:
{
  system,
  users,
}:

let
  configLib = import (configRoot + "/lib");
  mkUser = configLib.mkUser { inherit configRoot; };
  resolvePackages = configLib.resolvePackages;

  modulesRoot = configRoot + "/modules";

  systemInfo = nixpkgs.lib.systems.elaborate system;
  platform = if systemInfo.isDarwin then "darwin" else "nixos";
  systemBuilder = if systemInfo.isDarwin then inputs.darwin.lib.darwinSystem else nixpkgs.lib.nixosSystem;

  systemData = import (configRoot + "/system/${platform}/data.nix");
  specialArgs = {
    inherit inputs host users configRoot modulesRoot systemInfo systemData resolvePackages mkUser;
  };
in
assert (systemInfo.isDarwin || systemInfo.isLinux)
  || throw "mkSystem ${host}: unsupported system ${system}.";
assert (
  builtins.isList users
  && users != [ ]
  && builtins.all (username:
    builtins.isString username
    && builtins.match "^[a-z][a-z0-9_-]{0,31}$" username != null
  ) users
) || throw "mkSystem ${host}: users must be a nonempty list of valid usernames.";
assert builtins.length (nixpkgs.lib.unique users) == builtins.length users
  || throw "mkSystem ${host}: users must not contain duplicates.";

systemBuilder {
  inherit system specialArgs;

  modules = [
    {
      nixpkgs.overlays = overlays;
      nixpkgs.config.allowUnfree = true;
    }
    (configRoot + "/system/${platform}/${host}")

    {
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.extraSpecialArgs = specialArgs;
      home-manager.backupFileExtension = "bak";
    }
    inputs.home-manager.${platform + "Modules"}.home-manager

    inputs.opnix.${platform + "Modules"}.default
    ({ config, lib, ... }:
      let
        hasSecrets = account:
          account.secrets != { }
          || lib.any (secrets: secrets != { }) (lib.attrValues account.userSecrets);
      in
      {
        services.onepassword-secrets = {
          enable = lib.mkDefault (
            lib.any hasSecrets (lib.attrValues config.services.onepassword-secrets.accounts)
          );
          accounts.default.auth.tokenFile = lib.mkDefault "/etc/opnix-token";
        };
      }
    )
  ] ++ map (username: (mkUser username).systemModule) users;
}
