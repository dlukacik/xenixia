# nightly PostgreSQL dumps to /var/lib/postgresql-backup (on rpool/state), which Sanoid snapshots and Restic sends to B2
{...}: {
  flake.modules.nixos.databases = {config, ...}: {
    services.postgresqlBackup = {
      enable = config.services.postgresql.enable;
      backupAll = true;
      location = "/var/lib/postgresql-backup";
      startAt = "03:00"; # before Restic at 03:30
    };
  };
}
