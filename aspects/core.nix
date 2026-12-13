{
    flake.modules.nixos.core = { config, pkgs, ... }: {
        time.timeZone = "Europe/Vienna";
        i18n.defaultLocale = "en_US.UTF-8";

        system.nixos.label = "xenixia";
        system.nixos.distroName = "xēnixia";

        users.users.dmluk = {
            isNormalUser = true;
            description = "D. Lukacik";
            extraGroups = [ "wheel" "networkmanager" ];
        };

        system.stateVersion = "26.05";
    };
}
