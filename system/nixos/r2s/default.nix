{
  imports = [
    ../default.nix
    ./boot
  ];

  r2s.boot.method = "uboot-efi";

  hardware.deviceTree.name = "rockchip/rk3328-nanopi-r2s.dtb";

  networking.firewall.enable = false;
  networking.proxy.default = "http://10.10.20.128:8080/";
  networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Requires a working wlan0 driver. The old out-of-tree AIC8800
  # driver and firmware are not included in this repository.
  networking.wireless = {
    enable = true;
    interfaces = [ "wlan0" ];
    # Provision dormitory=<passphrase> before boot, readable only by root.
    secretsFile = "/etc/nixos-secrets/r2s-wifi.conf";
    networks."Are-U-OK?".pskRaw = "ext:dormitory";
  };
}
