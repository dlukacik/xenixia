# Uptime Kuma (is it up?), Beszel (how is it doing?), ntfy (tell my phone), Glance (start page)
{...}: {
  flake.modules.nixos.monitoring = {
    config,
    pkgs,
    ...
  }: let
    cfg = config.xenixia;
  in {
    services.uptime-kuma = {
      enable = true;
      settings = {
        HOST = "127.0.0.1";
        PORT = "3001";
      };
    };

    services.ntfy-sh = {
      enable = true;
      settings = {
        base-url = "https://ntfy.${cfg.domain}";
        listen-http = "127.0.0.1:2586";
        behind-proxy = true;
        auth-default-access = "deny-all"; # create users with `ntfy user add`
      };
    };

    # Beszel: the hub is the dashboard and then the agent reports this machine's numbers to it.
    # other machines (nixVault, nixDesk) can run just the agent later!
    services.beszel.hub = {
      enable = true;
      host = "127.0.0.1";
      port = 8090;
    };
    sops.secrets.beszel_agent_env = {}; # KEY="ssh-ed25519 ..." copied from the hub when adding a system
    services.beszel.agent = {
      enable = true;
      environmentFile = config.sops.secrets.beszel_agent_env.path;
    };

    services.glance = {
      enable = true;
      settings = {
        server = {
          host = "127.0.0.1";
          port = 8082;
        };
        pages = [
          {
            name = "Home";
            columns = [
              {
                size = "full";
                widgets = [
                  {
                    type = "monitor";
                    title = "Services";
                    sites = map (name: {
                      title = name;
                      url = "https://${name}.${cfg.domain}";
                    }) (builtins.attrNames cfg.services);
                  }
                ];
              }
            ];
          }
        ];
      };
    };

    xenixia.services = {
      status.port = 3001;
      ntfy = {
        port = 2586;
        public = true;
      };
      beszel.port = 8090;
      home.port = 8082;
    };
  };
}
