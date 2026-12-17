# offsite copy to Backblaze B2 with restic. Hosts add the folders to back up via services.restic.backups.b2.paths
{...}: {
  flake.modules.nixos.restic = {config, ...}: {
    sops.secrets = {
      restic_password = {}; # repository password
      restic_b2_env = {}; # both B2_ACCOUNT_ID=... and B2_ACCOUNT_KEY=...
    };

    services.restic.backups.b2 = {
      repository = "b2:${config.networking.hostName}-xenixia:/"; # bucket per host
      passwordFile = config.sops.secrets.restic_password.path;
      environmentFile = config.sops.secrets.restic_b2_env.path;
      initialize = true;

      timerConfig = {
        OnCalendar = "03:30";
        Persistent = true;
        RandomizedDelaySec = "30m";
      };

      pruneOpts = [
        "--keep-daily 7"
        "--keep-weekly 5"
        "--keep-monthly 12"
        "--keep-yearly 3"
      ];
    };
  };
}
