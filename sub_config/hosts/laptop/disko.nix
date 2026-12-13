{ username, ... }: {
  fileSystems."/nix".neededForBoot = true;
  fileSystems."/persistent".neededForBoot = true;

  disko.devices.nodev = {
    "/" = {
      fsType = "tmpfs";
      mountOptions = [
        "size=25%"
        "mode=755"
      ];
    };
  };

  disko.devices.disk.main = {
    device = "/dev/disk/by-id/nvme-Netac_NVMe_SSD_250GB_AA000000530000000129";
    type = "disk";

    content.type = "gpt";

    content.partitions.boot = {
      name = "boot";
      size = "1M";
      type = "EF02";
    };

    content.partitions.esp = {
      name = "ESP";
      size = "1G";
      type = "EF00";

      content = {
        type = "filesystem";
        format = "vfat";
        mountpoint = "/boot";
        mountOptions = [
          "fmask=0077"
          "dmask=0077"
        ];
      };
    };

    content.partitions.swap = {
      size = "4G";

      content = {
        type = "swap";
        resumeDevice = true;
      };
    };

    content.partitions.root = {
      name = "root";
      size = "100%";

      content = {
        type = "btrfs";
        extraArgs = [ "-f" ];

        subvolumes = {
          "/persistent" = {
            mountOptions = [
              "subvol=persist"
              "noatime"
            ];
            mountpoint = "/persistent";
          };
          "/nix" = {
            mountOptions = [
              "subvol=nix"
              "noatime"
            ];
            mountpoint = "/nix";
          };
        };
      };
    };
  };

  disko.devices.disk.disk_d = {
    device = "/dev/disk/by-id/ata-WDC_WD10SPZX-24Z10_WD-WX61A293NC94";
    type = "disk";

    content = {
      type = "gpt";
      partitions = {
        storage = {
          size = "100%";
          content = {
            type = "btrfs";
            extraArgs = [ "-f" ]; # Внимание: форматирует диск при запуске disko!
            mountpoint = "/run/media/${username}/disk_d";
            mountOptions = [
              "compress=zstd"
              "noatime"
              "nofail" # Система загрузится, даже если диск физически отключат
              "x-gvfs-show"
            ];
            postMountHook = ''
              chown -R ${username}:users /run/media/${username}/disk_d
            '';
          };
        };
      };
    };
  };
}
