{...}: {
  flake.modules.nixos.dev = {pkgs, ...}: {
    home-manager.users.dmluk = {
      programs.zed-editor = {
        enable = true;
        extensions = ["nix"];
        extraPackages = with pkgs; [nixd];
      };

      programs.git = {
        enable = true;
        settings = {
          user.name = "dlukacik";
          user.email = "git@lukacik.xyz";
          init.defaultBranch = "main";
        };
      };

      programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
      };
    };
  };
}
