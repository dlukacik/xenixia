{inputs, ...}: {
  flake.modules.nixos.flatpak = {pkgs, ...}: {
    imports = [inputs.nix-flatpak.nixosModules.nix-flatpak];

    services.flatpak = {
      enable = true;
      update.auto = {
        enable = true;
        onCalendar = "weekly";
      };
      uninstallUnmanaged = false;
      packages = ["com.github.tchx84.Flatseal" "io.github.kolunmi.Bazaar"];
    };
  };
}
