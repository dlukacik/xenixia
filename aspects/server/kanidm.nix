# Kanidm for OIDC
{...}: {
  flake.modules.nixos.kanidm = {
    config,
    pkgs,
    ...
  }: let
    cfg = config.xenixia;
    certDir = config.security.acme.certs.${cfg.domain}.directory;
  in {
    services.kanidm = {
      package = pkgs.kanidm_1_12; # be careful with bumps
      server = {
        enable = true;
        settings = {
          domain = "id.${cfg.domain}";
          origin = "https://id.${cfg.domain}";
          bindaddress = "127.0.0.1:8444";
          tls_chain = "${certDir}/fullchain.pem";
          tls_key = "${certDir}/key.pem";
        };
      };
      client = {
        enable = true; # the `kanidm` admin command on the server
        settings.uri = "https://id.${cfg.domain}";
      };
    };

    users.users.kanidm.extraGroups = ["caddy"]; # read shared certificate
    security.acme.certs.${cfg.domain}.reloadServices = ["kanidm"];

    xenixia.services.id = {
      upstream = "https://127.0.0.1:8444";
      proxyExtra = ''
        transport http {
          tls_server_name id.${cfg.domain}
        }
      '';
    };
  };
}
