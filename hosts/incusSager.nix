{
  inputs,
  self,
  ...
}: let
  # fill in before first boot
  domain = "FILL-IN.example";
  lanAddress = "192.168.1.FILL-IN"; # reserve it in the router's DHCP settings
  acmeEmail = "FILL-IN@example.com";
in {
  flake.nixosConfigurations.incusSager = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = with self.modules.nixos; [
      ./hardware/incusSager.nix
      ../modules/disk-zfs.nix
      core
      boot
      secrets
      server
      zfs
      incus
      backupSource
      restic
      web
      adguard
      kanidm
      monitoring
      jellyfin
      library
      arr
      immich
      apps
      nextcloud
      norish
      databases
      ({pkgs, ...}: {
        xenixia = {
          inherit domain lanAddress acmeEmail;
          exposure = "netbird"; # see the notes at the end of aspects/server/web.nix
        };

        networking.hostName = "incusSager";
        networking.hostId = "8425e349";
        sops.defaultSopsFile = ../secrets/incusSager.yaml;

        disko.devices.disk.ssd.device = "/dev/disk/by-id/CHANGE-ME"; # for future SSD
        disko.devices.disk.hdd.device = "/dev/disk/by-id/ata-HGST_HTS721010A9E630_CHANGE-ME";

        boot.kernelParams = ["zfs.zfs_arc_max=4294967296"]; # ZFS RAM cache 4 GiB

        services.sanoid.datasets = {
          "rpool/state".useTemplate = ["frequent"];
          "tank/photos".useTemplate = ["frequent"];
          "tank/cloud".useTemplate = ["frequent"];
          "tank/media" = {
            useTemplate = ["media"];
            recursive = true;
          };
        };

        services.restic.backups.b2 = {
          paths = ["/var/lib" "/srv/photos" "/srv/cloud" "/srv/media/music"];
          exclude = [
            "/var/lib/incus" # containers get their own backup later
            "/var/lib/postgresql" # live database files and then the dumps in /var/lib/postgresql-backup are backed up
            "/var/lib/jellyfin/transcodes" # temporary files
          ];
        };

        # specific to sager laptop as a server
        services.logind.settings.Login = {
          HandleLidSwitch = "ignore";
          HandleLidSwitchExternalPower = "ignore";
        };
        services.thermald.enable = true;
        powerManagement.cpuFreqGovernor = "schedutil";

        # Haswell iGPU for Jellyfin, uses the older i965 VA-API driver
        hardware.graphics = {
          enable = true;
          extraPackages = [pkgs.intel-vaapi-driver];
        };
        environment.sessionVariables.LIBVA_DRIVER_NAME = "i965";
        systemd.services.jellyfin.environment.LIBVA_DRIVER_NAME = "i965";

        # GTX 860M is unused for now this keeps it unloaded
        boot.blacklistedKernelModules = ["nouveau" "nvidia"];
        services.udev.extraRules = ''
          ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{power/control}="auto"
        '';
      })
    ];
  };
}
