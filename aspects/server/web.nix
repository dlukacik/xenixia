# Shared web layer w/ one wildcard HTTPS certificate, Caddy in front of every service, and the rule for who can reach what!!
# For now (exposure = "netbird"): every service answers only to LAN/Netbird
# Later (exposure = "public"): services marked `public = true` also answer to world wide web...
{...}: {
  flake.modules.nixos.web = {
    config,
    lib,
    ...
  }: let
    cfg = config.xenixia;
    inherit (lib) mkOption types;

    # Addresses allowed when a service is not public, so in this case LAN ranges, localhost and Netbird (100.64.0.0/10)
    privateOnly = ''
      @outside not remote_ip private_ranges 100.64.0.0/10
      respond @outside "This service is only reachable over Netbird." 403
    '';

    isPublic = svc: cfg.exposure == "public" && svc.public;
    publicNames = lib.attrNames (lib.filterAttrs (_: isPublic) cfg.services);
  in {
    options.xenixia = {
      domain = mkOption {
        type = types.str;
        example = "home.example.com";
        description = "Every service becomes <name>.<domain>.";
      };

      lanAddress = mkOption {
        type = types.str;
        example = "192.168.1.10";
        description = "The server's fixed LAN address. AdGuard points every service name here.";
      };

      acmeEmail = mkOption {
        type = types.str;
        description = "Let's Encrypt sends certificate expiry warnings here.";
      };

      exposure = mkOption {
        type = types.enum ["netbird" "public"];
        default = "netbird";
        description = ''
          "netbird": nothing is reachable from the internet.
          "public": services with public = true are, once ports 80/443 reach this server.
        '';
      };

      dyndns = mkOption {
        type = types.bool;
        default = cfg.exposure == "public";
        description = ''
          Keep the public services' DNS records pointed at this home connection's IP.
          Turn off when a VPS relay holds the public address instead.
        '';
      };

      services = mkOption {
        default = {};
        description = "Services Caddy serves at <name>.<domain>. Each service file registers itself here.";
        type = types.attrsOf (types.submodule {
          options = {
            port = mkOption {
              type = types.nullOr types.port;
              default = null;
              description = "Local port to proxy to. null when the service writes its own Caddy config (FreshRSS).";
            };
            upstream = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Full upstream address when it is not http://127.0.0.1:<port>, e.g. an Incus container.";
            };
            proxyExtra = mkOption {
              type = types.lines;
              default = "";
              description = "Extra lines inside reverse_proxy { }.";
            };
            public = mkOption {
              type = types.bool;
              default = false;
              description = "Allow internet access when exposure = \"public\".";
            };
          };
        });
      };
    };

    config = {
      sops.secrets."cloudflare/dns_token" = {};
      sops.templates."acme-cloudflare.env".content = ''
        CF_DNS_API_TOKEN=${config.sops.placeholder."cloudflare/dns_token"}
      '';

      # wildcard certificate *.domain, proven via a DNS record
      security.acme = {
        acceptTerms = true;
        defaults.email = cfg.acmeEmail;
        certs.${cfg.domain} = {
          domain = "*.${cfg.domain}";
          extraDomainNames = [cfg.domain];
          dnsProvider = "cloudflare";
          environmentFile = config.sops.templates."acme-cloudflare.env".path;
          group = "caddy";
          reloadServices = ["caddy"];
        };
      };

      services.caddy = {
        enable = true;
        virtualHosts = lib.mapAttrs' (name: svc:
          lib.nameValuePair "${name}.${cfg.domain}" {
            useACMEHost = cfg.domain;
            extraConfig = lib.concatStringsSep "\n" (
              lib.optional (!isPublic svc) privateOnly
              ++ lib.optional (svc.port != null || svc.upstream != null) ''
                reverse_proxy ${
                  if svc.upstream != null
                  then svc.upstream
                  else "http://127.0.0.1:${toString svc.port}"
                } {
                  ${svc.proxyExtra}
                }
              ''
            );
          })
        cfg.services;
      };

      networking.firewall.allowedTCPPorts = [80 443];

      services.cloudflare-dyndns = lib.mkIf cfg.dyndns {
        enable = true;
        apiTokenFile = config.sops.secrets."cloudflare/dns_token".path;
        domains = map (n: "${n}.${cfg.domain}") publicNames;
        proxied = false; # DNS only
      };
    };
  };
}

# going public, eventually OPTIONS...
# option 1 public IP at home
# 1. Router: forward TCP 80 and 443 to xenixia.lanAddress. If the router sends everything through Windscribe, exclude this server (split tunnel / policy routing)
# 2. set host to xenixia.exposure = "public" and mark chosen services public = true
# 3. rebuild, so cloudflare-dyndns creates the A records
# option 2 VPS relay, such as Hetzner
# 1. Small NixOS VPS joins Netbird and forwards 80/443 to the server's Netbird IP
# 2. Host set to exposure = "public" and dyndns = false ... then point the A records at the VPS
# 3. The VPS arrives from a Netbird address, which counts as "private" here, so the relay only has to forward the public hostnames (Caddy on the VPS, or PROXY protocol)
# Either way: keep admin tools (Incus, AdGuard, Beszel, *arr) private and put Kanidm in front of anything without its own login.
