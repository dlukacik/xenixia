# nixVault on HP EliteDesk... pulls ZFS snapshots from incusSager every hour(?)
{
  inputs,
  self,
  ...
}: let
  ssd = "/dev/disk/by-id/ata-SAMSUNG_MZ7PD256HCGM-000H7_FILL-IN";
  sager = "incusSager.netbird.cloud"; # how nixVault reaches the server
in {
  flake.nixosConfigurations.nixVault = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = with self.modules.nixos; [
      ./hardware/nixVault.nix
      ../modules/disk-vault.nix
      core
      boot
      secrets
      server
      zfs
      ({config, ...}: {
        networking.hostName = "nixVault";
        networking.hostId = "3b7e91c4";
        sops.defaultSopsFile = ../secrets/nixVault.yaml;
        disko.devices.disk.ssd.device = ssd;

        boot.kernelParams = ["zfs.zfs_arc_max=1073741824"]; # 1 GiB cache

        # private key nixVault uses to log in to incusSager as "syncoid"
        sops.secrets.syncoid_ssh_key = {
          owner = "syncoid";
          mode = "0400";
        };

        services.syncoid = {
          enable = true;
          interval = "hourly";
          sshKey = config.sops.secrets.syncoid_ssh_key.path;
          commands."sager-state" = {
            source = "syncoid@${sager}:rpool/state";
            target = "vault/incoming/sager-state";
            # copy sanoid's snapshots
            extraArgs = ["--no-sync-snap" "--no-privilege-elevation"];
          };
        };

        # thin out old received snapshots... 30 daily, 12 monthly
        services.sanoid.datasets."vault/incoming/sager-state".useTemplate = ["backup"];
      })
    ];
  };
}
