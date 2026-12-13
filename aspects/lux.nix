{ inputs, ... }: {
    flake.modules.nixos.lux = { pkgs, ... }: {
        home-manager.users.dmluk.home.packages = [
            inputs.lux.packages.${pkgs.stdenv.hostPlatform.system}.lux-desktop
        ];
    };
}
