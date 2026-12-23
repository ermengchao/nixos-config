{
  services.btrfs.autoScrub.enable = true;

  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/disk/by-id/45C8B163-BC1B-49E7-8861-799E1D9269C9";

    content = {
      type = "gpt";

      partitions = {
        efi = {
          size = "1G";
          type = "EF00";
          label = "EFI";

          content = {
            type = "filesystem";
            format = "vfat";
            extraArgs = [ "-n" "BOOT" ];
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };

        root = {
          size = "100%";
          label = "ROOT";

          content = {
            type = "btrfs";
            extraArgs = [ "-f" "--label" "NixOS" ];

            subvolumes = {
              "/root" = {
                mountpoint = "/";
                mountOptions = [ "compress=zstd" ];
              };

              "/home" = {
                mountpoint = "/home";
                mountOptions = [ "compress=zstd" ];
              };

              "/nix" = {
                mountpoint = "/nix";
                mountOptions = [ "compress=zstd" "noatime" ];
              };
            };
          };
        };
      };
    };
  };
}
