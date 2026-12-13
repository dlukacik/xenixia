{ inputs, self, ... }: {
    flake.nixosConfigurations.nixBook = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
            self.modules.nixos.workstation
            self.modules.nixos.lux
            ../modules/disk-simple.nix
            {
                networking.hostName = "nixBook";
                disko.devices.disk.main.device = "/dev/nvme0n1";
            }
        ];
    };
}
