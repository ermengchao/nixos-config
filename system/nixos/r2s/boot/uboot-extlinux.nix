{ config, lib, pkgs, ... }:

let
  preBootCmds = ''
    usb start
    setenv boot_targets usb mmc1
  '';

  bootCmds = ''
    bootflow scan -lb
  '';
in
lib.mkIf (config.r2s.boot.method == "uboot-extlinux") {
  boot.loader.grub.enable = false;
  boot.loader.generic-extlinux-compatible.enable = true;

  fileSystems."/" = {
    device = "/dev/disk/by-label/ROOT";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/EFI";
    fsType = "ext4";
  };

  system.build.uboot = pkgs.buildUBoot {
    defconfig = "nanopi-r2s-rk3328_defconfig";
    extraMeta.platforms = [ "aarch64-linux" ];
    extraConfig = ''
      CONFIG_ROCKCHIP_EXTERNAL_TPL=y
      CONFIG_EFI_LOADER=n
      CONFIG_BOOTSTD_FULL=y
      CONFIG_USE_PREBOOT=y
      CONFIG_PREBOOT="${pkgs.lib.replaceStrings [ "\n" ] [ ";" ] preBootCmds}"
      CONFIG_BOOTCOMMAND="${pkgs.lib.replaceStrings [ "\n" ] [ ";" ] bootCmds}"
      CONFIG_CMD_SAVEENV=y
      CONFIG_CMD_ERASEENV=y
      CONFIG_DM_USB_GADGET=y
      CONFIG_USB_GADGET_DOWNLOAD=y
      CONFIG_USB_FUNCTION_ACM=y
      CONFIG_CONSOLE_MUX=y
    '';
    extraPatches = [
      ../patches/expand-kernel-image-addr-space.patch
    ];
    env = {
      ROCKCHIP_TPL = "${pkgs.rkbin}/bin/rk33/rk3328_ddr_400MHz_v1.21.bin";
      BL31 = "${pkgs.armTrustedFirmwareRK3328}/bl31.elf";
    };
    enableParallelBuilding = true;
    filesToInstall = [
      "idbloader.img"
      "u-boot.itb"
      "u-boot-rockchip.bin"
    ];
  };
}
