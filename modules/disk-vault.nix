# backup box layout w/ one SSD, one pool "vault"
# host sets disko.devices.disk.ssd.device. DESTRUCTIVE on install!!!
let
  poolDefaults = {
    compression = "zstd";
    atime = "off";
    xattr = "sa";
    acltype = "posixacl";
    mountpoint = "none";
  };

  mounted = path: {
    type = "zfs_fs";
    mountpoint = path;
    options.mountpoint = "legacy";
  };
in {
  disko.devices = {
    disk.ssd = {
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
              pool = "vault";
            };
          };
        };
      };
    };

    zpool.vault = {
      type = "zpool";
      options.ashift = "12";
      rootFsOptions = poolDefaults;
      datasets = {
        root = mounted "/";
        nix = mounted "/nix";
        log = mounted "/var/log";
        state = mounted "/var/lib";
        incoming = {
          type = "zfs_fs";
          options = {
            mountpoint = "none";
            canmount = "off";
          };
        };
        reserved = {
          type = "zfs_fs";
          options = {
            mountpoint = "none";
            refreservation = "10G";
          };
        };
      };
    };
  };
}
