{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib.generators) mkLuaInline;
  toLua = lib.generators.toLua { };

  mainMod = "SUPER";
  terminal = "kitty";
  explorer = "yazi";
  browser = lib.escapeShellArg (config.home.sessionVariables.BROWSER or "firefox");
  top = "btop";
  editor = "nvim";
  ide = "zeditor";

  bind = keys: dispatcher: flags: {
    _args = [
      keys
      (mkLuaInline dispatcher)
    ]
    ++ lib.optional (flags != { }) flags;
  };
  super = keys: bind "${mainMod} + ${keys}";
  exec = command: "hl.dsp.exec_cmd(${toLua command})";

  repeating = {
    repeating = true;
  };
  locked = {
    locked = true;
  };
  mouse = {
    mouse = true;
  };
  lockAndSuspend = exec "noctalia msg session lock-and-suspend";

  animate =
    leaf: speed: bezier: style:
    {
      inherit leaf speed bezier;
      enabled = true;
    }
    // lib.optionalAttrs (style != null) { inherit style; };
in
{
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    systemd.enable = true;
    xwayland.enable = true;

    # Register named curves before the animations that use them.
    importantPrefixes = [
      "$"
      "bezier"
      "curve"
      "name"
      "output"
    ];

    settings = {
      config = {
        xwayland.force_zero_scaling = true;
        cursor.no_hardware_cursors = 1;

        input = {
          kb_layout = "us,ru";
          kb_options = "grp:win_space_toggle";
          follow_mouse = 1;
          repeat_delay = 200;
          repeat_rate = 40;
          sensitivity = 0;
          accel_profile = "flat";

          touchpad = {
            natural_scroll = true;
            disable_while_typing = false;
            tap_to_click = true;
          };
        };

        general = {
          gaps_in = 3;
          gaps_out = 5;
          border_size = 2;
          layout = "dwindle";
        };

        decoration = {
          rounding = 8;

          shadow = {
            enabled = true;
            range = 60;
            offset = [
              1
              2
            ];
            render_power = 3;
            scale = 0.97;
          };

          blur = {
            enabled = true;
            size = 3;
            passes = 3;
            noise = 0.0117;
            contrast = 1.0;
            brightness = 1.0;
            vibrancy = 0.1696;
            vibrancy_darkness = 0.0;
            special = true;
            new_optimizations = true;
          };

          dim_special = 0.2;
          active_opacity = 0.95;
          inactive_opacity = 0.85;
          fullscreen_opacity = 1.0;
        };

        animations.enabled = true;

        dwindle = {
          preserve_split = true;
        };

        misc = {
          disable_hyprland_logo = true;
          force_default_wallpaper = 0;
          animate_manual_resizes = true;
          animate_mouse_windowdragging = true;
          enable_swallow = true;
          focus_on_activate = true;
        };
      };

      env =
        lib.mapAttrsToList
          (name: value: {
            _args = [
              name
              value
            ];
          })
          {
            XCURSOR_THEME = "Bibata-Modern-Ice";
            XCURSOR_SIZE = "24";
            NIXOS_OZONE_WL = "1";
            GTK_THEME = "Nightfox-Dark";
            QT_AUTO_SCREEN_SCALE_FACTOR = "1";
            ELECTRON_EXTRA_FLAGS = "--force-device-scale-factor=1";
            QT_QPA_PLATFORMTHEME = "qt6ct";
            QT_QPA_PLATFORMTHEME_QT6 = "qt6ct";
            EDITOR = editor;
            VISUAL = ide;
          };

      curve =
        lib.mapAttrsToList
          (name: points: {
            _args = [
              name
              {
                type = "bezier";
                inherit points;
              }
            ];
          })
          {
            linear = [
              [
                0
                0
              ]
              [
                1
                1
              ]
            ];
            md3_standard = [
              [
                0.2
                0
              ]
              [
                0
                1
              ]
            ];
            md3_decel = [
              [
                0.05
                0.7
              ]
              [
                0.1
                1
              ]
            ];
            md3_accel = [
              [
                0.3
                0
              ]
              [
                0.8
                0.15
              ]
            ];
            overshot = [
              [
                0.05
                0.9
              ]
              [
                0.1
                1.1
              ]
            ];
            crazyshot = [
              [
                0.1
                1.5
              ]
              [
                0.76
                0.92
              ]
            ];
            hyprnostretch = [
              [
                0.05
                0.9
              ]
              [
                0.1
                1.0
              ]
            ];
            menu_decel = [
              [
                0.1
                1
              ]
              [
                0
                1
              ]
            ];
            menu_accel = [
              [
                0.38
                0.04
              ]
              [
                1
                0.07
              ]
            ];
            easeInOutCirc = [
              [
                0.85
                0
              ]
              [
                0.15
                1
              ]
            ];
            easeOutCirc = [
              [
                0
                0.55
              ]
              [
                0.45
                1
              ]
            ];
            easeOutExpo = [
              [
                0.16
                1
              ]
              [
                0.3
                1
              ]
            ];
            softAcDecel = [
              [
                0.26
                0.26
              ]
              [
                0.15
                1
              ]
            ];
            md2 = [
              [
                0.4
                0
              ]
              [
                0.2
                1
              ]
            ];
          };

      animation = [
        (animate "windows" 6 "md3_decel" "popin 60%")
        (animate "windowsIn" 6 "md3_decel" "popin 60%")
        (animate "windowsOut" 6 "md3_accel" "popin 60%")
        (animate "border" 20 "default" null)
        (animate "fade" 6 "md3_decel" null)
        (animate "layersIn" 6 "menu_decel" null)
        (animate "layersOut" 1 "menu_accel" null)
        (animate "fadeLayersIn" 4 "menu_decel" null)
        (animate "fadeLayersOut" 1 "menu_accel" null)
        (animate "workspaces" 14 "menu_decel" "slide")
        (animate "specialWorkspace" 6 "md3_decel" "slidevert")
      ];

      monitor = {
        output = "";
        mode = "preferred";
        position = "auto";
        scale = 1;
      };

      gesture = {
        fingers = 3;
        direction = "horizontal";
        action = "workspace";
      };

      on._args = [
        "hyprland.start"
        (mkLuaInline ''function() hl.exec_cmd("noctalia") end'')
      ];

      bind = [
        # Power and session
        (super "SHIFT + Delete" (exec "systemctl suspend") { })
        (super "Delete" (exec "shutdown now") { })
        (super "CTRL + Delete" (exec "reboot") { })
        (super "SHIFT + Q" "hl.dsp.exit()" { })
        (bind "XF86PowerOff" lockAndSuspend locked)
        (bind "switch:on:Lid Switch" lockAndSuspend locked)

        # Windows
        (super "F1" (exec ''"$HOME/.config/hypr/scripts/keybind.sh"'') { })
        (super "Q" "hl.dsp.window.close()" { })
        (super "F" "hl.dsp.window.fullscreen()" { })
        (super "W" ''hl.dsp.window.float({ action = "toggle" })'' { })
        (super "SHIFT + P" "hl.dsp.window.pin()" { })
        (bind "ALT + Tab" "hl.dsp.window.cycle_next()" { })
        (super "mouse:272" "hl.dsp.window.drag()" mouse)
        (super "mouse:273" "hl.dsp.window.resize()" mouse)

        (super "left" "hl.dsp.window.resize({ x = -40, y = 0, relative = true })" repeating)
        (super "right" "hl.dsp.window.resize({ x = 40, y = 0, relative = true })" repeating)
        (super "up" "hl.dsp.window.resize({ x = 0, y = -40, relative = true })" repeating)
        (super "down" "hl.dsp.window.resize({ x = 0, y = 40, relative = true })" repeating)

        # Workspaces
        (super "mouse_down" ''hl.dsp.focus({ workspace = "e+1" })'' { })
        (super "mouse_up" ''hl.dsp.focus({ workspace = "e-1" })'' { })
        (super "code:49" ''hl.dsp.focus({ workspace = "-1" })'' { })
        (super "SHIFT + code:49" ''hl.dsp.window.move({ workspace = "-1", follow = false })'' { })
        (super "S" "hl.dsp.workspace.toggle_special()" { })
        (super "SHIFT + S" ''hl.dsp.window.move({ workspace = "special", follow = true })'' { })

        # Noctalia
        (super "P" (exec "noctalia msg screenshot-region") { })
        (super "SHIFT + W" (exec "noctalia msg wallpaper-next") { })
        (super "V" (exec "noctalia msg panel-toggle clipboard") { })
        (super "A" (exec "noctalia msg panel-toggle launcher") { })

        # Apps and scripts
        (super "T" (exec terminal) { })
        (super "SHIFT + T" (exec "Telegram") { })
        (super "B" (exec browser) { })
        (super "SHIFT + B" (exec "${browser} -P I2P") { })
        (super "E" (exec "${terminal} -e ${explorer}") { })
        (super "Z" (exec ide) { })
        (super "N" (exec ''${terminal} -e zsh -ic "notepad; exit"'') { })
        (super "U" (exec ''bash "$HOME/.config/hypr/scripts/rgb_sync.sh"'') { })
        (super "SHIFT + code:201" (exec ''bash "$HOME/.config/hypr/scripts/random-sound.sh"'') { })
        (bind "CTRL + SHIFT + Escape" (exec "${terminal} ${top}") { })
        (bind "code:156" (exec ''${terminal} -e zsh -ic "rebuild"'') { })
      ]
      ++ lib.concatLists (
        lib.mapAttrsToList
          (key: direction: [
            (super key "hl.dsp.focus({ direction = ${toLua direction} })" { })
            (super "SHIFT + ${key}" "hl.dsp.window.move({ direction = ${toLua direction}, group_aware = true })"
              { }
            )
          ])
          {
            h = "left";
            j = "down";
            k = "up";
            l = "right";
          }
      )
      ++ lib.concatLists (
        lib.genList (
          key:
          let
            number = toString key;
            workspace = if key == 0 then "10" else number;
          in
          [
            (super number "hl.dsp.focus({ workspace = ${workspace} })" { })
            (super "SHIFT + ${number}" "hl.dsp.window.move({ workspace = ${workspace}, follow = false })" { })
          ]
        ) 10
      )
      ++ lib.mapAttrsToList (key: command: bind key (exec "noctalia msg ${command}") repeating) {
        XF86AudioPlay = "media toggle";
        XF86AudioPause = "media toggle";
        XF86AudioNext = "media next";
        XF86AudioPrev = "media previous";
        XF86AudioMute = "volume-mute";
        XF86AudioLowerVolume = "volume-down 2";
        XF86AudioRaiseVolume = "volume-up 2";
        XF86MonBrightnessUp = "brightness-up";
        XF86MonBrightnessDown = "brightness-down";
        XF86AudioMicMute = "mic-mute";
      };

      workspace_rule = {
        workspace = "s[true]";
        gaps_in = 6;
        gaps_out = 10;
      };

      window_rule = [
        {
          match.class = "^org\\.telegram\\.desktop$";
          workspace = "special";
        }
        {
          match.class = "^discord$";
          workspace = "special";
        }
        {
          match.class = "^vesktop$";
          workspace = "special";
        }
        {
          match = {
            class = "^kitty$";
            title = "^termfilechooser$";
          };
          float = true;
          center = true;
          size = [
            800
            600
          ];
          border_size = 10;
        }
        {
          match.title = ".*Picture-in-Picture.*";
          float = true;
          pin = true;
          size = [
            480
            270
          ];
          move = [
            "monitor_w*0.75"
            "monitor_h*0.10"
          ];
        }
        {
          match.class = "^zen-beta$";
          opacity = "0.90 0.90";
        }
      ];

      layer_rule = {
        match.namespace = "^noctalia-bar-.+$";
        blur = true;
        ignore_alpha = 0.2;
      };
    };

    extraConfig = ''
      -- Apply runtime files after Home Manager's monitor and theme defaults.
      require("monitors")
      require("workspaces")

      local theme = require("noctalia")
      if type(theme) == "table" and type(theme.apply_theme) == "function" then
        theme.apply_theme()
      end

      hl.bind(${toLua "${mainMod} + R"}, function()
        local monitor = hl.get_active_monitor()
        if not monitor then
          return
        end

        local transform = (monitor.transform + 1) % 4
        hl.monitor({
          output = monitor.name,
          mode = ("%dx%d@%.3f"):format(monitor.width, monitor.height, monitor.refresh_rate),
          position = ("%dx%d"):format(monitor.x, monitor.y),
          scale = monitor.scale,
          transform = transform,
        })
        hl.notification.create({
          text = ("%s: %d°"):format(monitor.name, transform * 90),
          duration = 2000,
          icon = "info",
        })
      end)
    '';
  };

  home.activation.hyprlandLuaStubs =
    lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ]
      ''
        hyprland_config_dir=${lib.escapeShellArg "${config.xdg.configHome}/hypr"}
        run mkdir -p "$hyprland_config_dir"
        for file in monitors.lua workspaces.lua noctalia.lua; do
          path="$hyprland_config_dir/$file"
          [ -e "$path" ] || run touch "$path"
        done
      '';

  home.packages = [ pkgs.bibata-cursors ];
}
