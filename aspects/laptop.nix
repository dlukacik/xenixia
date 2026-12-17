# this is for anything battery powered!
{...}: {
  flake.modules.nixos.laptop = {...}: {
    services.power-profiles-daemon.enable = true;
    services.upower.enable = true;
  };
}
