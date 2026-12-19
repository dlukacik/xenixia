# Requests and downloads: Seerr sends to Sonarr (TV)/Radarr(films)/Lidarr (music)... Prowlarr finds indexers, Bazarr fetches subtitles, qBittorrent downloads.
# Downloads sit inside tank/media/video so Sonarr and Radarr can hardlink finished files into the library instead of copying them (hardlinks don't cross ZFS datasets).
{...}: {
  flake.modules.nixos.arr = {config, ...}: let
    media = {
      group = "media";
    };
  in {
    services = {
      sonarr = {enable = true;} // media;
      radarr = {enable = true;} // media;
      lidarr = {enable = true;} // media;
      prowlarr.enable = true;
      bazarr = {enable = true;} // media;
      seerr.enable = true;

      qbittorrent = {
        enable = true;
        group = "media";
        webuiPort = 8083;
        torrentingPort = 51413;
      };
    };

    users.groups.media = {};

    systemd.tmpfiles.rules = [
      "d /srv/media/video/downloads 2775 qbittorrent media -"
      "d /srv/media/video/tv 2775 root media -"
      "d /srv/media/video/movies 2775 root media -"
    ];

    xenixia.services = {
      requests = {
        port = 5055;
        public = true; # Seerr has its own login (Jellyfin accounts)
      };
      tv.port = 8989;
      movies.port = 7878;
      lidarr.port = 8686;
      indexers.port = 9696;
      subtitles.port = 6767;
      torrents.port = 8083;
    };
  };
}
