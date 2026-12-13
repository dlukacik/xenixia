{ inputs, self, ... }: {
    flake.nixosConfigurations.nixVM = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
            self.modules.nixos.workstation
            ../modules/disk-simple.nix
            "${inputs.nixpkgs}/nixos/modules/profiles/qemu-guest.nix"
            {
                networking.hostName = "nixVM";
                disko.devices.disk.main.device = "/dev/vda";
                users.users.dmluk.initialPassword = "test";

                # for full installs in virt-manager: clipboard + clean shutdown
                services.qemuGuest.enable = true;
                services.spice-vdagentd.enable = true;

                # only applies to `build-vm`, never to a real install
                virtualisation.vmVariant = {
                virtualisation = {
                    memorySize = 6144;
                    cores = 4;
                    qemu.options = [ "-device virtio-vga-gl" "-display gtk,gl=on" ];
                };
            };
        }
    ];
  };
}
