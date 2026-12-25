{inputs, ...}: {
  flake.modules.nixos.desktop = {pkgs, ...}: {
    imports = [
      inputs.luciole.nixosModules.default
      inputs.mango.nixosModules.mango
    ];

    # compositors... both for now, needs testing. but umbriel may have better integration with the rest of the shell, which is neat!
    programs.umbriel.enable = true;

    # programs.noctalia.enable = true;
    programs.noctalia.systemd.enable = true;
    programs.noctalia.recommendedServices.enable = true;

    # greeter/log in screen
    services.displayManager.noctalia-greeter.enable = true;

    # file manager... maybe also yazi?
    programs.luciole.enable = true;
    services.gvfs.enable = true;

    programs.mango.enable = true;
    programs.gpu-screen-recorder.enable = true; # screen_recorder
    services.udisks2.enable = true; # udiskie

    # generates ~/.config/mango/config.conf
    home-manager.users.dmluk = {
        home.packages = with pkgs; [
          nix-search-tv            # nix-search
          python3                  # super-productivity, thunderbird-companion
          sqlite pulseaudio        # handy (sqlite3, pactl)
          wlr-randr wdisplays wl-mirror  # mango-displays
          udiskie slurp xdg-utils
        ];

      imports = [
        inputs.mango.hmModules.mango
        inputs.noctalia.homeModules.default
      ];

      programs.noctalia = {
        enable = true;
        package = null;
        settings.theme.templates = {
          enable_builtin_templates = true;
          builtin_ids = ["kitty" "helix" "btop" "mango" "luciole" "gtk3" "gtk4" "qt" "umbriel"];

          enable_community_templates = true;
          community_ids = [
            "yazi" "zen-browser" "thunderbird" "obsidian" "discord" "zed" "libreoffice"
            "bat" "fzf" "starship"
          ];
        };

        settings.plugins = {
          auto_update = "all";
          enabled = [
            # nix
            "mindnbytes/nix-status"
            "knyrps/nix-search"

            # my apps
            "noctalia/bitwarden"
            "redxtech/super-productivity"
            "ooodnakov/handy"
            "davemhammer/obsidian"
            "mdj2812/thunderbird-companion"

            # desktop
            "kenn/keybind-cheatsheet"
            "ezequiel/mango_layouts"
            "prponkshe/mango-displays"
            "noctalia/umbriel-companion"
            "noctalia/umbriel-shaders"
            "aristides/udiskie"
            "liamwh/emoji-picker"
            "nightwatch75/file-search"

            # extras
            "noctalia/timer"
            "noctalia/screen_recorder"
            "noctalia/lyrics"
            "noctalia/kaomoji"
            "dotnetrob/cat"
          ];
        };

        settings.plugin_settings."mindnbytes/nix-status".flake_dir = "/home/dmluk/xenixia";

      };

      wayland.windowManager.mango = {
        enable = true;
        bottomPrefixes = ["source"];

        settings = {
          # exec_once = "noctalia";
          layer_animations = 0; # noctalia animates its own panels

          # temporary until Noctalia theming
          border_px = 2;
          border_radius = 6;
          gap_inner_horizontal = 5;
          gap_inner_vertical = 5;
          gap_outer_horizontal = 10;
          gap_outer_vertical = 10;

          source_optional = "~/.config/mango/noctalia.conf";

          # Keyboard and touchpad
          xkb_rules_layout = "us";
          tap_to_click = 1;

          # use mouse to resize windows w/ super key
          mousebind = [
            "SUPER,btn_left,moveresize,curmove"
            "SUPER,btn_right,moveresize,curresize"
          ];

          # semi default keybindings
          bind =
            [
              # session
              "SUPER,r,reload_config"
              "SUPER+SHIFT,q,quit"

              # apps
              "SUPER,Return,spawn,kitty"

              # noctalia
              "SUPER,space,spawn,noctalia msg panel-toggle launcher"
              "SUPER,s,spawn,noctalia msg panel-toggle control-center"
              "SUPER,comma,spawn,noctalia msg settings-toggle"

              # windows
              "SUPER,q,killclient,"
              "SUPER,f,togglefullscreen,"
              "SUPER,v,togglefloating,"
              "SUPER,Tab,toggleworkspaceoverview,all"

              # focus
              "SUPER,Left,focusdir,left"
              "SUPER,Right,focusdir,right"
              "SUPER,Up,focusdir,up"
              "SUPER,Down,focusdir,down"

              # Move windows
              "SUPER+SHIFT,Left,move_client,left"
              "SUPER+SHIFT,Right,move_client,right"
              "SUPER+SHIFT,Up,move_client,up"
              "SUPER+SHIFT,Down,move_client,down"

              # media keys
              "NONE,XF86AudioRaiseVolume,spawn,noctalia msg volume-up"
              "NONE,XF86AudioLowerVolume,spawn,noctalia msg volume-down"
              "NONE,XF86AudioMute,spawn,noctalia msg volume-mute"
              "NONE,XF86MonBrightnessUp,spawn,noctalia msg brightness-up"
              "NONE,XF86MonBrightnessDown,spawn,noctalia msg brightness-down"
            ]
            # mango tags... super+n switches tag, super+shift+n moves the window there. will i remember to use these? who knows!
            ++ builtins.concatLists (builtins.genList (i: let
                n = toString (i + 1);
              in [
                "SUPER,${n},view,${n},0"
                "SUPER+SHIFT,${n},tag,${n},0"
              ])
              9);
        };
      };
    };
  };
}
