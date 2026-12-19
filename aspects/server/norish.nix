# Norish (recipes) as Incus container
# to update, change a tag below, rebuild
{...}: {
  flake.modules.nixos.norish = {
    config,
    pkgs,
    ...
  }: let
    ph = config.sops.placeholder;
    host = "10.0.100.1";
  in {
    sops.secrets = {
      "norish/db_password" = {owner = "postgres";};
      "norish/valkey_password" = {};
      "norish/obscura_token" = {};
      "norish/master_key" = {};
    };

    sops.templates."norish.env".content = ''
      DATABASE_URL=postgres://norish:${ph."norish/db_password"}@${host}:5432/norish
      VALKEY_URL=valkey://:${ph."norish/valkey_password"}@${host}:6380
      OBSCURA_CDP_TOKEN=${ph."norish/obscura_token"}
      MASTER_KEY=${ph."norish/master_key"}
    '';
    sops.templates."obscura.env".content = ''
      OBSCURA_CDP_TOKEN=${ph."norish/obscura_token"}
    '';

    xenixia.ociApps = {
      norish-obscura = {
        image = "norishapp/obscura:0.2.7-norish.1";
        address = "10.0.100.21";
        environmentFile = config.sops.templates."obscura.env".path;
      };
      norish = {
        image = "norishapp/norish:latest"; # pin an exact version tag
        address = "10.0.100.20";
        volumes.uploads = "/app/uploads";
        environment = {
          AUTH_URL = "https://recipes.${config.xenixia.domain}";
          OBSCURA_ENDPOINT = "ws://10.0.100.21:9222";
          UPLOADS_DIR = "/app/uploads";
          TRUSTED_PROXIES = host;
        };
        environmentFile = config.sops.templates."norish.env".path;
      };
    };

    services.postgresql = {
      enable = true;
      enableTCPIP = true; # firewall keeps 5432 off LAN
      ensureDatabases = ["norish"];
      ensureUsers = [
        {
          name = "norish";
          ensureDBOwnership = true;
        }
      ];
      authentication = ''
        host norish norish 10.0.100.0/24 scram-sha-256
      '';
    };
    # set database password from sops
    systemd.services.postgresql-setup.postStart = ''
      psql -tA -c "ALTER USER norish PASSWORD '$(cat ${config.sops.secrets."norish/db_password".path})'"
    '';

    services.redis.package = pkgs.valkey;
    services.redis.servers.norish = {
      enable = true;
      bind = null;
      port = 6380;
      requirePassFile = config.sops.secrets."norish/valkey_password".path;
    };

    xenixia.services.recipes.upstream = "http://10.0.100.20:3000";
  };
}
