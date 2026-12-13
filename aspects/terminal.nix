{ ... }: {
    flake.modules.nixos.terminal = { pkgs, ... }: {
        programs.zsh.enable = true;
    };

    flake.modules.homeManager.terminal = { config, pkgs, lib, ... }:
      let

        starshipLayout = (pkgs.formats.toml { }).generate "starship.toml" {
          add_newline = false;
          format = "$directory$git_branch$git_status$character";
          character.success_symbol = "[λ](bold yellow)";
          character.error_symbol = "[λ](bold red)";
        };

        starshipPath = "${config.xdg.stateHome}/starship.toml";
      in {
        programs.starship.enable = true;

        home.sessionVariables.STARSHIP_CONFIG = starshipPath;
        systemd.user.sessionVariables.STARSHIP_CONFIG = starshipPath;

        home.activation.starshipConfig =
          lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            run install -Dm644 ${starshipLayout} ${starshipPath}
          '';

        programs.fastfetch = {
          enable = true;
          settings = {
            logo = {
              source = "${../assets/fastfetch/xenixia.txt}";
              type = "file";
              color = { "1" = "yellow"; "2" = "magenta"; };
              padding.right = 2;
            };
            display.separator = "  ";
            modules = [
              "title" "separator"
              "os" "kernel" "uptime" "packages"
              "shell" "wm" "terminal"
              "cpu" "gpu" "memory" "disk" "battery"
              "break" "colors"
            ];
          };
        };

        programs.kitty = {
          enable = true;
          extraConfig = "include themes/noctalia.conf";
        };

        programs.helix = {
            enable = true;
            defaultEditor = true;
            settings.theme = "noctalia";
        };

        programs.yazi.enable = true;

        programs.zsh = {
            enable = true;
            enableCompletion = true;
            oh-my-zsh = {
                enable = true;
                plugins = [ "git" "sudo" ];
            };
        };

        programs.nh.enable = true;

        programs.btop = {
          enable = true;
          settings.color_theme = "noctalia";
        };

        programs.bat.enable = true;

        programs.zoxide = {
            enable = true;
            enableZshIntegration = true;
        };

        programs.fzf = {
            enable = true;
            enableZshIntegration = true;
        };

        home.packages = with pkgs; [
            alejandra
            typst
            bitwarden-cli
        ];
    };
}
