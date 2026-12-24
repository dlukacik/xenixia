{
  description = "xenixia - a reproducible and humanistic NixOS infrastructure";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";

    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium = {
      url = "github:/oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lux = {
      url = "git+ssh://git@github.com/dlukacik/lux";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mango = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    sonora.url = "github:sonorahq/sonora";
  };

  outputs = inputs @ {flake-parts, ...}:
    flake-parts.lib.mkFlake {inherit inputs;} {
      systems = ["x86_64-linux"];

      # future host files and aspects live here!
      imports = [
        inputs.flake-parts.flakeModules.modules

        ./installer

        ./aspects/core.nix
        ./aspects/terminal.nix
        ./aspects/fonts.nix
        ./aspects/audio.nix
        ./aspects/hardware.nix
        ./aspects/networking.nix
        ./aspects/boot.nix
        ./aspects/desktop.nix
        ./aspects/flatpak.nix
        ./aspects/media.nix
        ./aspects/unfree.nix
        ./aspects/communication.nix
        ./aspects/office.nix
        ./aspects/study.nix
        ./aspects/utilities.nix
        ./aspects/browsers.nix
        ./aspects/dev.nix
        ./aspects/creative.nix
        ./aspects/virt.nix
        ./aspects/lux.nix
        ./aspects/workstation.nix
        ./aspects/secrets.nix
        ./aspects/performance.nix
        ./aspects/laptop.nix
        ./aspects/gaming.nix
        ./aspects/nvidia.nix

        ./aspects/server/zfs.nix
        ./aspects/server/base.nix
        ./aspects/server/incus.nix
        ./aspects/server/jellyfin.nix
        ./aspects/server/backup-source.nix
        ./aspects/server/restic.nix
        ./aspects/server/web.nix
        ./aspects/server/adguard.nix
        ./aspects/server/kanidm.nix
        ./aspects/server/monitoring.nix
        ./aspects/server/library.nix
        ./aspects/server/arr.nix
        ./aspects/server/immich.nix
        ./aspects/server/apps.nix
        ./aspects/server/nextcloud.nix
        ./aspects/server/norish.nix
        ./aspects/server/databases.nix

        ./hosts/nixBook.nix
        ./hosts/nixVM.nix
        ./hosts/nixDesk.nix
        ./hosts/incusSager.nix
        ./hosts/nixVault.nix
      ];
    };
}
