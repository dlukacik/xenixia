{
  flake.modules.nixos.boot = {...}: {
    boot.loader.limine.enable = true;
    boot.loader.limine.efiSupport = true;
    boot.loader.limine.maxGenerations = 12;
    boot.loader.efi.canTouchEfiVariables = true;

    boot.plymouth.enable = true;
    boot.plymouth.theme = "bgrt"; #temporary! pending custom theme being ready :)

    boot.kernelParams = ["quiet" "splash"];
    boot.consoleLogLevel = 3;
  };
}
