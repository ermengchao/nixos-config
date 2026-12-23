{ lib, systemInfo, host, systemData, modulesRoot, ... }:

let
  username = builtins.baseNameOf ./.;
  inherit (systemInfo) isLinux isDarwin;
  data = import ./data { inherit systemData; };
  references = import ./secret-references.nix;
  systemModules = modulesRoot + "/system/nixos";
in
{
  imports = lib.optionals isLinux [
    (import (systemModules + "/users.nix") {
      inherit username;
      inherit (data) authorizedKeys;
    })
    (import (systemModules + "/user-secrets.nix") { inherit username references; })
  ];

  config = lib.mkMerge [
    (lib.mkIf isLinux {
      users.users.${username} = {
        uid = 501;
        hashedPassword = lib.mkDefault "$6$Ll4BrtlvG9uVk1LG$8YaBUyhaVOejRTn6fqxYjybSV8NgAhtRFrjA/nQx30SZVmcDUwVp5f8cvAMDRIaeYdlY4QR0SvfHguvDCEOm0.";
      };
      nix.settings.trusted-users = [ username ];
    })
    (lib.mkIf (isLinux && host == "orb") {
      users.users.${username} = {
        extraGroups = [ "wheel" "orbstack" ];
        hashedPassword = null;
      };
    })
    (lib.mkIf isDarwin {
      users.users.${username}.home = lib.mkDefault "/Users/${username}";
    })
  ];
}
