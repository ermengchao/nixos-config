{ lib, pkgs, modulesPath, modulesRoot, resolvePackages, ... }:

let
  packageModules = import ../packages.nix {
    inherit modulesRoot pkgs resolvePackages;
    packages = [ "podman" ];
  };
in
{
  imports = [
    ../default.nix
    "${modulesPath}/virtualisation/lxc-container.nix"
    ./orbstack.nix
  ] ++ packageModules;

  system.stateVersion = "26.05";

  networking.hostName = "nixos";

  security.sudo.wheelNeedsPassword = false;
  services.openssh.enable = lib.mkForce false;

  # This being `true` leads to a few nasty bugs, change at your own risk!
  users.mutableUsers = false;


  networking = {
    dhcpcd.enable = false;
    resolvconf.enable = false;
    useDHCP = false;
    useHostResolvConf = false;
  };

  systemd.network = {
    enable = true;
    networks."50-eth0" = {
      matchConfig.Name = "eth0";
      networkConfig = {
        DHCP = "ipv4";
        IPv6AcceptRA = true;
      };
      linkConfig.RequiredForOnline = "routable";
    };
  };

  # Extra certificates from OrbStack.
  security.pki.certificates = [
    ''
      -----BEGIN CERTIFICATE-----
MIIDczCCAlugAwIBAgIRANoHMDV5PQ2lBnPHm95JEMQwDQYJKoZIhvcNAQELBQAw
TDEkMCIGA1UECgwbU3VyZ2UgR2VuZXJhdGVkIENBIEMyMTJFN0Y2MSQwIgYDVQQD
DBtTdXJnZSBHZW5lcmF0ZWQgQ0EgQzIxMkU3RjYwHhcNMjUwNDA5MTUwMDIzWhcN
MzUwNDA3MTUwMDIzWjBMMSQwIgYDVQQKDBtTdXJnZSBHZW5lcmF0ZWQgQ0EgQzIx
MkU3RjYxJDAiBgNVBAMMG1N1cmdlIEdlbmVyYXRlZCBDQSBDMjEyRTdGNjCCASIw
DQYJKoZIhvcNAQEBBQADggEPADCCAQoCggEBAMpgkZeiwcYJ/oOOw9cVWw5Sgj3F
FQzxrCe8P9APqY0aYVNGEvECHNZ7UJXXOV5pMqCg0c6qNiZTsdwI44mK8/wn7Rgm
3P9KkzDUuf3XFdbQgDIG4wXs7pU2KumKv8DkGciN62ZINI94QUWfnOt0229hm1yv
y/rLd510Gbe73vGgWHMA0jL4e3pplbxyFyH+V2BQGsskCGmFT1QBT1hKNw7YmTzD
uB1n38bZQqqM3cQYiEtIFrpiPfLbCZAmoTeCHr/nnIr+hxRS/SVNCb1axseOOzzY
N+RjHMHYj+kbrJtgvCtinA1cjo9ZBv+tTU+/9tHmWn4lNX2mZi6dvd8PXq0CAwEA
AaNQME4wHQYDVR0OBBYEFDivwxB+7+ziZTqv2ZFDx+oazO3pMB8GA1UdIwQYMBaA
FDivwxB+7+ziZTqv2ZFDx+oazO3pMAwGA1UdEwQFMAMBAf8wDQYJKoZIhvcNAQEL
BQADggEBADuj7/QhTRRgcKJEZPjFq6reyWlHPrr8wtIZeV9l9n21q3zjaDex1dX8
UA7GmiWIPsUaVK3SX8EMv5WDAXW+HidAC68eGQMd9Yfjvhk7at0WTAJURkcBa4vo
CFkyfD4WEiKhZrcSQnaUHURpjvf27EZMg4AqaQAYN93AUfSxmyG8sn4C7JwchGzt
rfwjqTmImLfq5lAY4jpOo0q/TfRETGqhqnNSBYkZ6HpyN44iV2ihcYYk2pKqBg3U
n+WHDGsXXX1spjls63YgdQc7/dXbZeGn8+9q+B2qfOYr0Uj2JDdj3OH73CMpEbQT
Lx1d3Wa5BjA7sQMdYUaB+g+6+Yrfpl4=
-----END CERTIFICATE-----

-----BEGIN CERTIFICATE-----
MIICDDCCAbKgAwIBAgIQc35K6JnTBbYeWN2xIHFhkDAKBggqhkjOPQQDAjBmMR0w
GwYDVQQKExRPcmJTdGFjayBEZXZlbG9wbWVudDEeMBwGA1UECwwVQ29udGFpbmVy
cyAmIFNlcnZpY2VzMSUwIwYDVQQDExxPcmJTdGFjayBEZXZlbG9wbWVudCBSb290
IENBMB4XDTI1MTIxMjIxMTkxMFoXDTM1MTIxMjIxMTkxMFowZjEdMBsGA1UEChMU
T3JiU3RhY2sgRGV2ZWxvcG1lbnQxHjAcBgNVBAsMFUNvbnRhaW5lcnMgJiBTZXJ2
aWNlczElMCMGA1UEAxMcT3JiU3RhY2sgRGV2ZWxvcG1lbnQgUm9vdCBDQTBZMBMG
ByqGSM49AgEGCCqGSM49AwEHA0IABL+LWU3r/WZJWmGJAyW1i++WyySn+etuMtA1
cbCzWoJWnzQENo3i+R8j+NoF8m47aS6I2+tULcbIZ/cebm+EvTCjQjBAMA4GA1Ud
DwEB/wQEAwIBBjAPBgNVHRMBAf8EBTADAQH/MB0GA1UdDgQWBBRvPgC36Nldwp17
eQjEBQPRxjLjijAKBggqhkjOPQQDAgNIADBFAiBixlXp1FLNbeaSpo+tmt+r5BPj
nM4R8ESRiJ6odxXF1AIhAIKJ8LHHXPZldUlk30OsS25zJlodv7s/PCukXXPc53vk
-----END CERTIFICATE-----

    ''
  ];
}
