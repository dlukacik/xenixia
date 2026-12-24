{...}: {
  flake.modules.nixos.fonts = {pkgs, ...}: {
    fonts = {
      packages = with pkgs; [
        paper-mono
        noto-fonts
        noto-fonts-color-emoji
      ];

      fontconfig.defaultFonts = {
        monospace = ["Paper Mono"];
        emoji = ["Noto Color Emoji"];
      };
    };

    home-manager.users.dmluk.programs.kitty.font = {
      name = "Paper Mono";
      size = 11;
    };
  };
}
