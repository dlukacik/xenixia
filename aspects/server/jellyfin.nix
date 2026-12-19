# Jellyfin with Intel iGPU transcoding... future switch to dedicated card? media lives on tank/media/video
{...}: {
  flake.modules.nixos.jellyfin = {...}: {
    services.jellyfin = {
      enable = true;
      openFirewall = true; # port 8096
    };

    # read access to media and access to the GPU (/dev/dri)
    users.groups.media = {};
    users.users.jellyfin.extraGroups = ["media" "video" "render"];
    users.users.dmluk.extraGroups = ["media"];

    # group-writable media folder
    systemd.tmpfiles.rules = ["d /srv/media/video 2775 root media -"];

    # https://watch.<domain>
    xenixia.services.watch.port = 8096;
  };
}
