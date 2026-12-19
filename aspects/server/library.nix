# Navidrome (music), Audiobookshelf (audiobooks, podcasts), Stump (comics, books), Aurral (music discovery)
# files live on tank under /srv/media, shared through the "media" group (see jellyfin.nix)
{...}: {
  flake.modules.nixos.library = {config, ...}: {
    services.navidrome = {
      enable = true;
      settings = {
        Address = "127.0.0.1";
        Port = 4533;
        MusicFolder = "/srv/media/music";
      };
    };

    services.audiobookshelf = {
      enable = true;
      host = "127.0.0.1";
      port = 8000;
    };

    services.stump = {
      enable = true;
      port = 10001;
    };

    services.aurral = {
      enable = true;
      port = 3005; # 3001 is taken by Uptime Kuma
      directories = ["/srv/media/music"];
    };

    users.groups.media = {};
    users.users = {
      navidrome.extraGroups = ["media"];
      audiobookshelf.extraGroups = ["media"];
      stump.extraGroups = ["media"];
      aurral.extraGroups = ["media"];
    };

    systemd.tmpfiles.rules = [
      "d /srv/media/music 2775 root media -"
      "d /srv/media/audiobooks 2775 root media -"
      "d /srv/media/books 2775 root media -"
    ];

    xenixia.services = {
      music = {
        port = 4533;
        public = true;
      };
      audiobooks = {
        port = 8000;
        public = true;
      };
      books = {
        port = 10001;
        public = true;
      };
      discover.port = 3005;
    };
  };
}
