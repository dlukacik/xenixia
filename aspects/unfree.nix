{...}: {
  flake.modules.nixos.unfree = {lib, ...}: {
    nixpkgs.config.allowUnfreePredicate = pkg:
      builtins.elem (lib.getName pkg) ["beeper" "obsidian" "steam" "steam-unwrapped" "nvidia-x11" "nvidia-settings"];
  };
}
