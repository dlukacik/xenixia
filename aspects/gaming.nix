{...}: {
  flake.modules.nixos.gaming = {pkgs, ...}: {
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };

    programs.steam = {
      enable = true;
      gamescopeSession.enable = true;
    };
    programs.gamescope.enable = true;
    programs.gamemode.enable = true; # run games with: gamemoderun %command%

    users.users.dmluk.extraGroups = ["gamemode"];
    home-manager.users.dmluk.programs.mangohud.enable = true;

    # spinning disks only
    services.udev.extraRules = ''
      ACTION=="add|change", KERNEL=="sd[a-z]*", ATTR{queue/rotational}=="1", ATTR{queue/scheduler}="bfq", RUN+="${pkgs.hdparm}/bin/hdparm -B 254 -S 0 /dev/%k"
    '';
  };
}
