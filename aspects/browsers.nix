{inputs, ...}: {
  flake.modules.nixos.browsers = {pkgs, ...}: {
    home-manager.users.dmluk.home.packages = [
      inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    imports = [inputs.helium.nixosModules.default];

    programs.helium = {
      enable = true;
      flags = [];
      policies = {
        PasswordManagerEnabled = false;
        BrowserSignin = 0;
      };
    };
  };
}
