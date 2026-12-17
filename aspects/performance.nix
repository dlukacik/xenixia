# speed tuning w/ CachyOS kernel, zram, and CachyOS-style sysctls...
# this is hardware neutral but it could be manually overriden by a host for cpu specific tuning
{inputs, ...}: {
  flake.modules.nixos.performance = {
    lib,
    pkgs,
    ...
  }: {
    # prebuilt CachyOS kernels... must be active (one rebuild) before the kernel switch below
    nix.settings = {
      extra-substituters = ["https://cache.lantian.pub/lantian"];
      extra-trusted-public-keys = ["lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="];
    };

    nixpkgs.overlays = [inputs.nix-cachyos-kernel.overlays.pinned];

    # BORE scheduler and Clang LTO
    boot.kernelPackages = lib.mkDefault pkgs.cachyosKernels.linuxPackages-cachyos-bore-lto;

    # compressed swap in RAM instead of a swap partition
    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 100;
    };

    boot.kernel.sysctl = {
      "vm.swappiness" = 150;
      "vm.page-cluster" = 0;
      "vm.vfs_cache_pressure" = 50;
      "kernel.nmi_watchdog" = 0;
    };

    # CachyOS process priority rules
    services.ananicy = {
      enable = true;
      package = pkgs.ananicy-cpp;
      rulesProvider = pkgs.ananicy-rules-cachyos;
    };

    services.fstrim.enable = true; # weekly SSD trim
  };
}
