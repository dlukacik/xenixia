# two pool ZFS layout: SSD = rpool (system, containers), HDD = tank (media, photos, etc).
# host sets disko.devices.disk.{ssd,hdd}.device. DESTRUCTIVE on install, wipes both disks!!!
let
  poolDefaults = {
    compression = "zstd";
    atime = "off";
    xattr = "sa";
    acltype = "posixacl";
    mountpoint = "none";
  };

  mounted = path: extra: {
    type = "zfs_fs";
    mountpoint = path;
    options = {mountpoint = "legacy";} // extra;
  };
in {
  disko.devices = {
    disk = {
      ssd = {
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = ["umask=0077"];
              };
            };
            zfs = {
              size = "100%";
              content = {
                type = "zfs";
                pool = "rpool";
              };
            };
          };
        };
      };

      hdd = {
        type = "disk";
        content = {
          type = "gpt";
          partitions.zfs = {
            size = "100%";
            content = {
              type = "zfs";
              pool = "tank";
            };
          };
        };
      };
    };

    zpool = {
      rpool = {
        type = "zpool";
        options.ashift = "12"; # 4K sectors
        rootFsOptions = poolDefaults;
        datasets = {
          root = mounted "/" {}; # rebuildable from Git
          nix = mounted "/nix" {}; # rebuildable
          log = mounted "/var/log" {};
          state = mounted "/var/lib" {}; # every native service's data: snapshotted + backed up
          incus = {
            type = "zfs_fs";
            options.mountpoint = "none"; # handed to Incus as its storage pool
          };
          reserved = {
            type = "zfs_fs";
            options = {
              mountpoint = "none";
              refreservation = "20G"; # emergency space
            };
          };
        };
      };

      tank = {
        type = "zpool";
        options.ashift = "12";
        rootFsOptions = poolDefaults // {recordsize = "1M";};
        datasets = {
          "media" = {
            type = "zfs_fs";
            options.mountpoint = "none";
          };
          "media/music" = mounted "/srv/media/music" {}; # Navidrome
          "media/video" = mounted "/srv/media/video" {}; # Jellyfin, *arr (downloads/ lives inside for hardlinks)
          "media/books" = mounted "/srv/media/books" {}; # Stump
          "media/audiobooks" = mounted "/srv/media/audiobooks" {}; # Audiobookshelf
          photos = mounted "/srv/photos" {}; # Immich
          cloud = mounted "/srv/cloud" {}; # Nextcloud
        };
      };
    };
  };
}
