# FreshRSS (feeds), linkding (bookmarks, possibly depreciated in the future), Homebox (home inventory)
{...}: {
  flake.modules.nixos.apps = {config, ...}: let
    cfg = config.xenixia;
  in {
    sops.secrets.freshrss_admin_password = {owner = "freshrss";};
    services.freshrss = {
      enable = true;
      webserver = "caddy"; # FreshRSS writes its own Caddy site; web.nix adds the cert and access rule
      virtualHost = "rss.${cfg.domain}";
      baseUrl = "https://rss.${cfg.domain}";
      passwordFile = config.sops.secrets.freshrss_admin_password.path;
    };

    services.linkding = {
      enable = true;
      port = 9090;
    };

    services.homebox = {
      enable = true;
      settings = {
        HBOX_WEB_HOST = "127.0.0.1";
        HBOX_WEB_PORT = "7745";
      };
    };

    xenixia.services = {
      rss = {}; # no port: FreshRSS serves itself through Caddy
      links.port = 9090;
      inventory.port = 7745;
    };
  };
}
