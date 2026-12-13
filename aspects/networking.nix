{
  flake.modules.nixos.networking = {pkgs, ...}: {
    networking.networkmanager.enable = true;
    networking.firewall.enable = true;

    services.netbird.enable = true;
    programs.kdeconnect.enable = true;

    users.users.dmluk.extraGroups = ["networkmanager"];

    environment.systemPackages = with pkgs; [
      dnsutils
      mtr
      iw
    ];
  };
}
