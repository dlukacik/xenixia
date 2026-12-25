{
  flake.modules.nixos.boot = {
    config,
    lib,
    pkgs,
    ...
  }: let
    art = pkgs.callPackage ../packages/xenixia-boot {};
  in {
    boot.loader.limine = {
      enable = true;
      efiSupport = true;
      maxGenerations = 12;

      style = {
        wallpapers = ["${art}/share/xenixia/limine-wallpaper.png"];
        wallpaperStyle = "centered"; # no stretching on 16:10 screens
        backdrop = "000000";

        interface = {
          branding = "xenixia"; # no ē
          brandingColor = "DA702C";
          helpColor = "8B7EC8";
          helpColorBright = "D0A215";
        };

        graphicalTerminal = {
          foreground = "CECDC3";
          brightForeground = "FFFCF0";
          # black, red, green, brown, blue, magenta, cyan, gray
          palette = "100F0F;D14D41;879A39;D0A215;4385BE;CE5D97;3AA99F;CECDC3";
          # dark gray, bright red, bright green, yellow, bright blue, bright magenta, bright cyan, white
          brightPalette = "575653;DA702C;A0AF54;ECCB60;66A0C8;E47DA8;5ABDAC;FFFCF0";
        };
      };
    };
    boot.loader.efi.canTouchEfiVariables = true;

    boot.plymouth = {
      enable = true;
      themePackages = [art];
      theme = "xenixia";
      font = "${pkgs.paper-mono}/share/fonts/truetype/PaperMono-Regular.ttf"; # for the password prompt
    };

    boot.kernelParams = lib.mkIf config.boot.plymouth.enable ["quiet" "splash"]; # only with the splash, so servers keep a readable boot
    boot.consoleLogLevel = 3;
  };
}
