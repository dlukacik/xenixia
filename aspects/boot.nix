{
  flake.modules.nixos.boot = {
    config,
    lib,
    ...
  }: {
    boot.loader.limine.enable = true;
    boot.loader.limine.efiSupport = true;
    boot.loader.limine.maxGenerations = 12;
    boot.loader.efi.canTouchEfiVariables = true;

    boot.plymouth.enable = true;
    boot.plymouth.theme = "bgrt"; #temporary! pending custom theme being ready :)

    boot.kernelParams = lib.mkIf config.boot.plymouth.enable ["quiet" "splash"]; # only with the splash, so servers keep a readable boot
    boot.consoleLogLevel = 3;
  };
}
