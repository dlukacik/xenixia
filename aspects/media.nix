{inputs, ...}: {
  flake.modules.nixos.media = {...}: {
    nix.settings = {
      extra-substituters = ["https://sonora.cachix.org"];
      extra-trusted-public-keys = ["sonora.cachix.org-1:qbPeDsvZPbwUWHpQS5Oe0bjz5oHAVscHem+MCzwrc9Q="];
    };

    home-manager.users.dmluk = {
      imports = [inputs.sonora.homeModules.default];

      programs.sonora = {
        enable = true;
        settings = {
          gapless = true;
          stream_quality = "hi-res";
          close_to_tray = true;
          discord_presence = true;

          appearance = {
            theme = "dark";
            visualizer_style = "wave";
            rounding = "rounded";
          };
        };
      };
    };
  };
}
