{ config, lib, pkgs, ... }:

let
  preBootCmds = ''
    usb start
    setenv boot_targets mmc1 usb
  '';

  bootCmds = ''
    bootflow scan -lb
  '';
in
lib.mkIf (config.r2s.boot.method == "uboot-efi") {
  boot.loader = { 
    systemd-boot = {
      enable = true;
      configurationLimit = 3;
      installDeviceTree = true;
    };
    grub = {
      enable = false;
      device = "nodev";
      efiSupport = true;
      efiInstallAsRemovable = true;
    };
    efi = {
      canTouchEfiVariables = false;
      efiSysMountPoint = "/boot";
    };
  };

  fileSystems."/" = {
    device = "/dev/disk/by-label/ROOT";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/EFI";
    fsType = "vfat";
  };

  system.build.uboot = pkgs.buildUBoot {
    defconfig = "nanopi-r2s-rk3328_defconfig";
    extraMeta.platforms = [ "aarch64-linux" ];
    extraConfig = ''
      CONFIG_EFI_LOADER=y
      CONFIG_CMD_BOOTEFI=y
      CONFIG_BOOTSTD_FULL=y
      CONFIG_BOOTMETH_EFILOADER=y
      CONFIG_USE_PREBOOT=y
      CONFIG_PREBOOT="${pkgs.lib.replaceStrings [ "\n" ] [ ";" ] preBootCmds}"
      CONFIG_BOOTCOMMAND="${pkgs.lib.replaceStrings [ "\n" ] [ ";" ] bootCmds}"
    '';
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
