{ lib, ... }:

{
  imports = [
    ./uboot-efi.nix
    ./uboot-extlinux.nix
  ];

  options.r2s.boot.method = lib.mkOption {
    type = lib.types.enum [ "uboot-efi" "uboot-extlinux" ];
    default = "uboot-efi";
  };

  config = {
    boot.kernelParams = [
      "console=ttyS2,1500000n8"
      "console=tty0"
      "earlycon=uart8250,mmio32,0xff130000"
    ];
  };
}
