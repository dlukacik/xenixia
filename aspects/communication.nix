{inputs, ...}: {
  flake.modules.nixos.communication = {pkgs, ...}: {
    home-manager.users.dmluk.home.packages = with pkgs; [
      vesktop
      beeper
    ];
  };
}
