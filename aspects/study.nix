{...}: {
  flake.modules.nixos.study = {pkgs, ...}: {
    home-manager.users.dmluk.home.packages = with pkgs; [
      anki
    ];

    services.flatpak.packages = [
      "org.jamovi.jamovi"
      "org.zotero.Zotero"
    ];
  };
}
