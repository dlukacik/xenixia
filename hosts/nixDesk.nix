{
  inputs,
  self,
  ...
}: {
  flake.nixosConfigurations.nixDesk = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = with self.modules.nixos; [
      workstation
      gaming
      nvidia
      ../modules/disk-simple.nix
      ({pkgs, ...}: {
        networking.hostName = "nixDesk";
        disko.devices.disk.main.device = "/dev/nvme0n1"; # check with lsblk before installing!

        # for i7-9700, use the CPU optimised build
        boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore-lto-x86_64-v3;
      })
    ];
  };
}
