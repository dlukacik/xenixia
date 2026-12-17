# Every xenixia server... headless, SSH-only access, Netbird, no desktop bits and also bobs
{inputs, ...}: {
  flake.modules.nixos.server = {
    lib,
    pkgs,
    ...
  }: {
    imports = [
      inputs.disko.nixosModules.disko
      inputs.home-manager.nixosModules.home-manager # secrets.nix configures SSH through it
    ];

    home-manager.useGlobalPkgs = true;
    home-manager.users.dmluk.home.stateVersion = "26.05";

    boot.plymouth.enable = lib.mkForce false;
    boot.kernelParams = lib.mkForce [];

    networking.useNetworkd = true; # simple wired networking, no NetworkManager
    networking.useDHCP = true;
    networking.firewall.enable = true;

    services.netbird.enable = true;

    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false; # keys only
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
      };
    };

    users.users.dmluk.openssh.authorizedKeys.keys = [
      "ssh-ed25519 CHANGE-ME dmluk@nixBook"
    ];

    environment.systemPackages = with pkgs; [
      btop
      helix
      git
      smartmontools # disk health: smartctl -a /dev/sda
    ];

    services.smartd.enable = true;
  };
}
