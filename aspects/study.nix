{...}: {
  flake.modules.nixos.study = {pkgs, ...}: {
    home-manager.users.dmluk.home.packages = with pkgs; [
      anki
      zotero
    ];

    services.flatpak.packages = [
      "org.jamovi.jamovi"
    ];
  };
}
