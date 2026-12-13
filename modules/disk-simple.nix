{
  disko.devices.disk.main = {
    type = "disk";

    content = {
      type = "gpt"; # partition table
      partitions = {
        ESP = {
          # the boot partition
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = ["umask=0077"]; # only for root
          };
        };

        root = {
          # everything else
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };
}
