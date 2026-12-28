{ inputs, ... }:
{
  flake.homeModules.noctalia =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      home = config.home.homeDirectory;
      terminalChoice =
        if config.programs.kitty.enable then
          "kitty"
        else if config.programs.ghostty.enable then
          "ghostty"
        else
          "xterm";
      scripts = "${home}/.dotfiles/modules/home/programs/waybar";
      # a machine that already ignores the lid (grimlock) does not need the lid button
      lidSleeps = osConfig.services.logind.settings.Login.HandleLidSwitch != "ignore";
    in
    {
      imports = [
        inputs.noctalia.homeModules.default
      ];
      home.file.".face".source = ./face.png;
      # each wallpaper in the repo is linked on its own, so the folder stays writable
      # for wallpapers that are not in the repo
      home.file."Pictures/Wallpapers" = {
        source = ../../../../wallpapers;
        recursive = true;
      };

      # v5 wraps Terminal=true apps in $TERMINAL (v4 appLauncher.terminalCommand)
      home.sessionVariables.TERMINAL = terminalChoice;

      # noctalia v5, ported from the v4 (quickshell) config kept in ./_v4.nix
      # GTK colors come from noctalia (gtk3/gtk4 templates write noctalia.css next to gtk.css;
      # its apply hook is a no-op once gtk.css already imports it)
      gtk = {
        enable = true;
        theme = {
          package = pkgs.adw-gtk3;
          name = "adw-gtk3-dark";
        };
        gtk3.extraCss = ''@import url("noctalia.css");'';
        gtk4.extraCss = ''@import url("noctalia.css");'';
      };

      # while this runs, logind does nothing when the lid closes. The lid button on the bar starts
      # and stops it, and it is off after every boot.
      systemd.user.services.lid-awake = lib.mkIf lidSleeps {
        Unit.Description = "Keep the laptop running with the lid closed";
        Service.ExecStart = lib.concatStringsSep " " [
          "${pkgs.systemd}/bin/systemd-inhibit"
          "--what=handle-lid-switch"
          "--who=lid-awake"
          "--why=lid-button"
          "--mode=block"
          "${pkgs.coreutils}/bin/sleep infinity"
        ];
      };

      programs.noctalia = {
        enable = true;

        settings = {
          shell = {
            corner_radius_scale = 0.0; # square panels, popups, cards
            avatar_path = "${home}/.face";
            telemetry_enabled = false;
            screen_time_enabled = true;
            clipboard_enabled = true;
            animation = {
              enabled = true;
              speed = 1.0;
            };
            panel = {
              transparency_mode = "soft"; # v4 translucentWidgets + 0.93 panel opacity
              borders = false; # v4 boxBorderEnabled = false
              shadow = false; # v4 enableShadows = false
              launcher_position = "center";
            };
            launcher = {
              sort_by_usage = true;
              app_grid = true; # v4 viewMode = "grid"
              categories = true;
              providers.session.global = true; # v4 enableSessionSearch
            };
          };

          # palette generated from the current wallpaper (live: changes with the wallpaper),
          # on true black. stylix still supplies font + default wallpaper.
          theme = {
            source = lib.mkForce "wallpaper";
            mode = lib.mkForce "dark";
            wallpaper_scheme = "soft";
            pure_black_dark = true;
            templates = {
              enable_builtin_templates = true;
              builtin_ids = [
                "kitty"
                "gtk3"
                "gtk4"
              ];
              enable_community_templates = true;
              community_ids = [
                "fzf"
                "pywalfox" # firefox, via the pywalfox extension
              ];
            };
          };

          wallpaper = {
            enabled = true;
            fill_mode = "crop";
            fill_color = "#000000";
            directory = ""; # XDG Pictures (v4 pointed at a dir that doesn't exist here)
            transition = [
              "fade"
              "disc"
              "stripes"
              "wipe"
              "pixel"
              "honeycomb"
            ];
            transition_duration = 1500;
            transition_on_startup = true; # v4 skipStartupTransition = false
            automation = {
              enabled = false;
              interval_seconds = 300;
              order = "random";
            };
          };

          lockscreen = {
            enabled = true;
            blur_intensity = 0.63;
            tint_intensity = 0.0;
            transition = [ "zoom" ];
          };

          notification = {
            enable_daemon = true;
            layer = "overlay"; # v4 overlayLayer
            keep_dismissed_in_history = true;
          };

          osd = {
            position = "bottom_center";
            hide_delay_ms = 2000;
            follow_focused_output = true; # popup only on the focused monitor, not all of them
          };

          location = {
            auto_locate = false;
            address = "Hyderabad";
          };

          weather = {
            enabled = true;
            unit = "celsius";
            effects = true;
          };

          control_center = {
            # v5 allows 6 shortcuts; v4's 7th was nightlight
            shortcuts = [
              { type = "wifi"; }
              { type = "bluetooth"; }
              { type = "wallpaper"; }
              { type = "notification"; }
              { type = "power_profile"; }
              { type = "caffeine"; }
            ];
            media.show_visualizer = false;
          };

          bluetooth.connect_when_enabled = true; # v4 bluetoothAutoConnect
          audio.enable_overdrive = true; # allow volume above 100%
          brightness.enable_ddcutil = true; # external monitor brightness over DDC/CI
          nightlight.enabled = false;
          dock.enabled = false;
          desktop_widgets.enabled = false;

          # hypridle owns idle/lock timeouts
          idle.behavior = {
            lock.enabled = false;
            screen-off.enabled = false;
          };

          bar.main = {
            position = "top";
            background_opacity = 1.0;
            radius = 0; # square bar (was 12)
            margin_edge = 4;
            margin_ends = 8;
            thickness = 38;
            widget_spacing = 10;
            shadow = false;

            # every widget gets its own pill so they read as separate items
            capsule = true;
            capsule_padding = 8;
            capsule_opacity = 0.9;
            capsule_radius = 0.0; # square widget pills
            auto_hide = false;
            reserve_space = true;

            start = [
              "clock"
              "group:sysmon"
              "media"
            ];
            # workspace numbers; hovering shows each workspace's app icons inside its square
            center = [ "workspaces" ];
            end = [
              "group:deadlines"
            ]
            ++ lib.optional lidSleeps "lid-awake"
            ++ [
              "group:status"
              "control-center"
            ];

            capsule_group = [
              {
                id = "sysmon";
                members = [
                  "cpu"
                  "cpu-temp"
                  "ram"
                ];
                padding = 10.0;
                radius = 0.0;
                widget_spacing = 14;
              }
              {
                id = "deadlines";
                members = [
                  "grad-deadline"
                  "conf-deadline"
                ];
                padding = 10.0;
                radius = 0.0;
                widget_spacing = 16;
              }
              {
                id = "status";
                members = [
                  "bluetooth"
                  "network"
                  "battery"
                ];
                padding = 10.0;
                radius = 0.0;
                widget_spacing = 12;
              }
            ];
          };

          widget = {
            clock = {
              format = "{:%a %d %b, %H:%M}";
              tooltip_format = "{:%H:%M %a, %b %d}";
            };

            # v4 SystemMonitor showed cpu usage, cpu temp and memory
            cpu = {
              type = "sysmon";
              stat = "cpu_usage";
              label_min_width = 30.0; # stop width jitter as values change
            };
            cpu-temp = {
              type = "sysmon";
              stat = "cpu_temp";
              label_min_width = 30.0; # stop width jitter as values change
            };
            ram = {
              type = "sysmon";
              stat = "ram_used";
              label_min_width = 30.0; # stop width jitter as values change
            };

            media = {
              artist_first = true;
              max_length = 145;
              title_scroll = "on_hover";
              hide_when_no_media = true;
            };

            # local plugin in ./plugins/workspaces: the built-in accordion can only unfold the
            # taskbar beside the numbers, this puts each workspace's icons inside its square
            workspaces = {
              type = "wignesh/workspaces:pills";
              pill_width = 30;
              pill_height = 26;
              icon_size = 18;
            };

            # v4 CustomButton textCommand -> local plugin in ./plugins/cmdtext
            grad-deadline = {
              type = "wignesh/cmdtext:cmd";
              command = "bash ${scripts}/grad.sh";
              glyph = "ghost";
            };
            conf-deadline = {
              type = "wignesh/cmdtext:cmd";
              command = "bash ${scripts}/conf.sh";
              glyph = "toilet-paper";
            };

            # local plugin in ./plugins/lidawake
            lid-awake.type = "wignesh/lidawake:toggle";

            network.show_label = false; # v4 displayMode = "onhover"
            battery.display_mode = "graphic";
            control-center.glyph = "settings";
          };

          plugins = {
            enabled = [
              "wignesh/cmdtext"
              "wignesh/lidawake"
              "wignesh/workspaces"
            ];
            auto_update = "official";
            source = [
              {
                name = "dotfiles";
                kind = "path";
                location = "${./plugins}";
                enabled = true;
              }
            ];
          };
        };
      };
    };
}
