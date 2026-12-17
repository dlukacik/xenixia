# Incus for containers and VMs
{...}: {
  flake.modules.nixos.incus = {...}: {
    virtualisation.incus = {
      enable = true;
      ui.enable = true; # web UI on https://<server>:8443

      preseed = {
        config."core.https_address" = ":8443";

        storage_pools = [
          {
            name = "default";
            driver = "zfs";
            config.source = "rpool/incus"; # dataset created by modules/disk-zfs.nix
          }
        ];

        networks = [
          {
            name = "incusbr0";
            type = "bridge";
            config = {
              "ipv4.address" = "10.0.100.1/24";
              "ipv4.nat" = "true";
              "ipv6.address" = "none";
            };
          }
        ];

        profiles = [
          {
            name = "default";
            devices = {
              root = {
                type = "disk";
                pool = "default";
                path = "/";
              };
              eth0 = {
                type = "nic";
                network = "incusbr0";
                name = "eth0";
              };
            };
          }
        ];
      };
    };

    networking.nftables.enable = true; #
    networking.firewall.trustedInterfaces = ["incusbr0"];
    networking.firewall.allowedTCPPorts = [8443];

    users.users.dmluk.extraGroups = ["incus-admin"]; # run `incus` without sudo!
  };
}
