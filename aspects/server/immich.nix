# Immich for photos... with the Haswell iGPU for video thumbnails
{...}: {
  flake.modules.nixos.immich = {...}: {
    services.immich = {
      enable = true;
      host = "127.0.0.1";
      port = 2283;
      mediaLocation = "/srv/photos"; # tank/photos
      accelerationDevices = ["/dev/dri/renderD128"];
    };

    users.users.immich.extraGroups = ["video" "render"];

    xenixia.services.photos = {
      port = 2283;
      public = true;
      proxyExtra = ''
        flush_interval -1
      ''; # shuld allow large uploads stream straight through
    };
  };
}
