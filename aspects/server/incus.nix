# Incus for containers and VMs, plus `xenixia.ociApps` which lets Docker/OCI images run as Incus app containers
{...}: {
  flake.modules.nixos.incus = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (lib) mkOption types;
    apps = config.xenixia.ociApps;

    # one small script per app... create it if missing, rebuild it when the image changes, then (re)apply network, volumes and environment
    ensureApp = name: app: ''
      set -eu
      incus remote list -f csv | grep -q '^docker,' \
        || incus remote add docker https://docker.io --protocol=oci --public

      if ! incus info ${name} >/dev/null 2>&1; then
        incus create docker:${app.image} ${name}
        incus config set ${name} user.xenixia.image=${app.image}
      fi

      if [ "$(incus config get ${name} user.xenixia.image)" != "${app.image}" ]; then
        incus stop ${name} --force || true
        incus rebuild docker:${app.image} ${name}
        incus config set ${name} user.xenixia.image=${app.image}
      fi

      incus config device override ${name} eth0 ipv4.address=${app.address} 2>/dev/null \
        || incus config device set ${name} eth0 ipv4.address=${app.address}

      ${lib.concatStrings (lib.mapAttrsToList (vol: path: ''
          incus storage volume show default ${name}-${vol} >/dev/null 2>&1 \
            || incus storage volume create default ${name}-${vol}
          incus config device show ${name} | grep -q '^${vol}:' \
            || incus config device add ${name} ${vol} disk pool=default source=${name}-${vol} path=${path}
        '')
        app.volumes)}

      ${lib.concatStrings (lib.mapAttrsToList (k: v: ''
          incus config set ${name} ${lib.escapeShellArg "environment.${k}=${v}"}
        '')
        app.environment)}
      ${lib.optionalString (app.environmentFile != null) ''
        while IFS='=' read -r key value; do
          [ -n "$key" ] && incus config set ${name} "environment.$key=$value"
        done < ${app.environmentFile}
      ''}

      incus config set ${name} boot.autostart=true
      incus restart ${name} 2>/dev/null || incus start ${name}
    '';
  in {
    options.xenixia.ociApps = mkOption {
      default = {};
      description = "OCI images to run as Incus app containers on incusbr0.";
      type = types.attrsOf (types.submodule {
        options = {
          image = mkOption {
            type = types.str;
            example = "norishapp/norish:v1.2.3";
            description = "Docker Hub image with an exact tag. Change the tag to update.";
          };
          address = mkOption {
            type = types.str;
            example = "10.0.100.20";
            description = "Fixed address on incusbr0 (10.0.100.0/24).";
          };
          volumes = mkOption {
            type = types.attrsOf types.str;
            default = {};
            description = "Incus volumes to keep across updates: name = path inside the container.";
          };
          environment = mkOption {
            type = types.attrsOf types.str;
            default = {};
          };
          environmentFile = mkOption {
            type = types.nullOr types.path;
            default = null;
            description = "KEY=value lines with secrets, e.g. a sops-nix template.";
          };
        };
      });
    };

    config = {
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

      systemd.services = lib.mapAttrs' (name: app:
        lib.nameValuePair "incus-app-${name}" {
          description = "Incus app container ${name}";
          wantedBy = ["multi-user.target"];
          after = ["incus.service" "incus-preseed.service" "network-online.target"];
          requires = ["incus.service"];
          wants = ["network-online.target"];
          path = [config.virtualisation.incus.clientPackage pkgs.gnugrep];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
          };
          script = ensureApp name app;
        })
      apps;
    };
  };
}
