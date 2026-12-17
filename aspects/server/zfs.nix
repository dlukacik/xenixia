# ZFS for servers... stuff like pool health, TRIM, and automatic snapshots matching modules/disk-zfs.nix
{...}: {
  flake.modules.nixos.zfs = {...}: {
    boot.supportedFilesystems = ["zfs"];
    boot.zfs.forceImportRoot = false;

    services.zfs = {
      autoScrub = {
        enable = true; # reads everything monthly
        interval = "monthly";
      };
      trim.enable = true; # SSD housekeeping
    };

    services.sanoid = {
      enable = true;
      templates = {
        # service data which changes often so mistakes need quick undo
        frequent = {
          hourly = 24;
          daily = 14;
          monthly = 3;
          autosnap = true;
          autoprune = true;
        };
        # big media... changes less, so snapshots mostly protect against accidental deletes
        media = {
          daily = 7;
          monthly = 2;
          autosnap = true;
          autoprune = true;
        };
        backup = {
          hourly = 0;
          daily = 30;
          monthly = 12;
          autosnap = false;
          autoprune = true;
        };
      };
    };
  };
}
