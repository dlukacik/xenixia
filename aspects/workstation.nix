{
  inputs,
  self,
  ...
}: {
  flake.modules.nixos.workstation = {
    imports = with self.modules.nixos; [
      inputs.home-manager.nixosModules.home-manager
      inputs.disko.nixosModules.disko

      core
      fonts
      audio
      hardware
      networking
      boot
      desktop
      flatpak
      media
      unfree
      communication
      office
      study
      utilities
      browsers
      dev
      creative
      secrets
      performance
    ];

    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    home-manager.users.dmluk = {
      imports = [self.modules.homeManager.terminal];
      home.stateVersion = "26.05";
    };
  };
}
