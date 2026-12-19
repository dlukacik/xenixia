# Nextcloud: files and sync
{...}: {
  flake.modules.nixos.nextcloud = {
    config,
    pkgs,
    ...
  }: let
    host = "cloud.${config.xenixia.domain}";
  in {
    services.nextcloud = {
      enable = true;
      package = pkgs.nextcloud35; # one major version per upgrade
      hostName = host;
      https = true;
      datadir = "/srv/cloud"; # tank/cloud
      database.createLocally = true;
      configureRedis = true;
      config.dbtype = "pgsql";
      # first login: sudo nextcloud-occ user:add dmluk && sudo nextcloud-occ group:adduser admin dmluk
      settings = {
        trusted_proxies = ["127.0.0.1"];
        overwriteprotocol = "https";
        default_phone_region = "SE";
      };
      maxUploadSize = "16G";
    };

    services.nginx.virtualHosts.${host}.listen = [
      {
        addr = "127.0.0.1";
        port = 8084;
      }
    ];

    xenixia.services.cloud = {
      port = 8084;
      public = true;
    };
  };
}
