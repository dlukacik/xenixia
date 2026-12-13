{...}: {
  flake.modules.nixos.utilities = {pkgs, ...}: {
    home-manager.users.dmluk.home.packages = with pkgs; [
      localsend
      handy
      openlogi
      pbpctrl
    ];

    services.flatpak.packages = [
      "io.scottlabs.reManager"
    ];

    programs.localsend.enable = true;
  };
}
