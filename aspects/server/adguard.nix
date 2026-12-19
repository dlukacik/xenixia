# AdGuard Home... ad blocking for LAN and Netbird, plus naming <service>.<domain>
{...}: {
  flake.modules.nixos.adguard = {config, ...}: let
    cfg = config.xenixia;
  in {
    services.adguardhome = {
      enable = true;
      mutableSettings = true;
      settings = {
        http.address = "127.0.0.1:3000"; # web UI only through Caddy
        dns = {
          bind_hosts = ["0.0.0.0"];
          port = 53;
          upstream_dns = ["https://dns.quad9.net/dns-query"];
          bootstrap_dns = ["9.9.9.9" "149.112.112.112"];
        };
        filtering = {
          protection_enabled = true;
          filtering_enabled = true;
          rewrites = [
            {
              domain = "*.${cfg.domain}";
              answer = cfg.lanAddress;
              enabled = true;
            }
          ];
        };
      };
    };

    networking.firewall = {
      allowedTCPPorts = [53];
      allowedUDPPorts = [53];
    };

    xenixia.services.adguard.port = 3000;
  };
}
