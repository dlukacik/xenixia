{...}: {
  flake.modules.nixos.nvidia = {config, ...}: {
    services.xserver.videoDrivers = ["nvidia"]; # also selects the driver on Wayland
    hardware.nvidia = {
      open = true; # Turing+; set false for Pascal (GTX 10) and older
      modesetting.enable = true; # for wayland compositors
      package = config.boot.kernelPackages.nvidiaPackages.stable;
    };
  };
}
