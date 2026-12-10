{
  config,
  pkgs,
  ...
}:
let
  home = config.home.homeDirectory;
  wallpapers = "${home}/Wallpapers";
  wallpaper = "${wallpapers}/gruvbox/street.jpg";

  capsuleGroup = id: direction: padding: members: {
    inherit id padding members;
    enabled = true;
    accordion = true;
    accordion_direction = direction;
    border = "outline";
    border_width = 1.0;
    fill = "surface_variant";
    opacity = 0.8;
  };

  loginBox =
    output: geometry:
    {
      inherit output;
      type = "login_box";
      box_height = 196.0;
      box_width = 810.0;
      rotation = 0.0;

      settings = {
        background_color = "surface_container";
        background_opacity = 0.88;
        background_radius = 12.0;
        center_password_text = false;
        input_opacity = 1.0;
        input_radius = 6.0;
        layout = "regular";
        show_caps_lock = true;
        show_keyboard_layout = true;
        show_login_button = true;
        show_media = true;
        show_media_controls = true;
        show_password_reveal = true;
        show_session_buttons = true;
        show_unlock_hint = true;
        show_weather = true;
      };
    }
    // geometry;

  lockscreenOutputs = {
    smkb0 = {
      cx = 960.0;
      cy = 997.77783203125;
      placement_height = 1200.0;
      placement_width = 1920.0;
    };
    smkbtest2 = {
      cx = 640.0;
      cy = 598.66668701171875;
      placement_height = 720.0;
      placement_width = 1280.0;
    };
    smkbtest = {
      cx = 960.0;
      cy = 898.0;
      placement_height = 1080.0;
      placement_width = 1920.0;
    };
    Unknown-1 = {
      box_width = 720.0;
      cx = 512.0;
      cy = 649.0;
      placement_height = 0.0;
      placement_width = 0.0;
    };
    HDMI-A-1 = {
      box_width = 720.0;
      cx = 960.0;
      cy = 961.0;
      placement_height = 1080.0;
      placement_width = 1920.0;
    };
    WL-1 = {
      cx = 939.00750732421875;
      cy = 790.0;
      placement_height = 972.0;
      placement_width = 1876.0;
    };
  };

  lockscreenOrder = [
    "smkb0"
    "smkbtest2"
    "smkbtest"
    "Unknown-1"
    "HDMI-A-1"
    "WL-1"
  ];
  loginBoxId = output: "lockscreen-login-box@${output}";
in
{
  home.packages = with pkgs; [
    adw-gtk3
    libsForQt5.qt5ct
    qt6Packages.qt6ct
  ];

  xdg.dataFile."noctalia/plugins/pguin/vpn_switcher".source =
    ../resources/noctalia-plugins/vpn_switcher;

  xdg.configFile."cava/config".text = ''
    [color]
    theme = "noctalia"
  '';

  programs.noctalia = {
    enable = true;
    systemd.enable = false;

    settings = {
      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Gruvbox";
        community_palette = "Gruvbox Material";
        wallpaper_scheme = "m3-content";

        templates = {
          enable_builtin_templates = true;
          builtin_ids = [
            "btop"
            "cava"
            "gtk3"
            "gtk4"
            "kitty"
            "qt"
            "umbriel"
          ];

          enable_community_templates = true;
          community_ids = [
            "claude-code"
            "zen-browser"
            "discord"
            "telegram"
            "blender"
            "neovim"
            "obsidian"
            "zed"
            "prismlauncher"
            "fastfetch"
            "obs"
            "bat"
            "tmux"
            "yazi"
          ];

          user = {
            kitty = {
              enabled = true;
              input_path = "${config.programs.noctalia.package}/share/noctalia/assets/templates/kitty/kitty.conf";
              output_path = "${config.xdg.configHome}/noctalia/generated/kitty-colors.conf";
              post_hook = "pkill -USR1 kitty || true";
            };
            neovim = {
              enabled = true;
              input_path = "${../resources/noctalia-templates/nvim-matugen.lua}";
              output_path = "${config.xdg.configHome}/nvim/lua/matugen.lua";
              post_hook = "pkill -SIGUSR1 nvim || true";
            };
            tmux = {
              enabled = true;
              input_path = "${../resources/noctalia-templates/tmux-colors.conf}";
              output_path = "${config.xdg.configHome}/tmux/noctalia-colors.conf";
              post_hook = ''tmux source-file "${config.xdg.configHome}/tmux/noctalia-colors.conf" >/dev/null 2>&1 || true'';
            };
          };
        };
      };

      audio.enable_sounds = false;

      battery.device."/org/freedesktop/UPower/devices/keyboard_dev_DA_02_F2_68_5B_C7".warning_threshold =
        30;

      calendar = {
        enabled = true;
        account.personal_icloud = {
          name = "ICloud";
          provider = "icloud";
          type = "caldav";
          username = "matveyfilimonov6729@gmail.com";
        };
      };

      wallpaper = {
        enabled = true;
        directory = wallpapers;
        default.path = wallpaper;
        last.path = wallpaper;
        monitors.HDMI-A-1.path = wallpaper;
      };

      plugins = {
        enabled = [
          "radimous/prismlauncher-instances"
          "tordex/nvtop"
          "andrewdems/vpn-manager"
        ];
        source = [
          {
            kind = "git";
            location = "https://github.com/noctalia-dev/official-plugins";
            name = "official";
          }
          {
            kind = "git";
            location = "https://github.com/noctalia-dev/community-plugins";
            name = "community";
          }
          {
            kind = "path";
            location = "${config.xdg.dataHome}/noctalia/plugins/pguin";
            name = "Local";
          }
        ];
      };

      plugin_settings."andrewdems/vpn-manager" = {
        auto_disconnect_on_trusted = false;
        trust_all_ethernet = false;
      };

      lockscreen_widgets = {
        enabled = false;
        schema_version = 2;
        widget_order = map loginBoxId lockscreenOrder;

        grid = {
          cell_size = 16;
          major_interval = 4;
          visible = true;
        };

        widget = builtins.listToAttrs (
          map (output: {
            name = loginBoxId output;
            value = loginBox output lockscreenOutputs.${output};
          }) lockscreenOrder
        );
      };

      bar.default = {
        position = "top";
        reserve_space = true;
        margin_edge = 0;
        margin_ends = 0;
        radius = 0;
        thickness = 36;
        padding = 8;
        widget_spacing = 8;
        background_opacity = 1.0;
        shadow = true;
        font_weight = 500;
        capsule = true;
        capsule_fill = "surface_variant";
        capsule_opacity = 0.8;
        capsule_border = "outline";
        concave_edge_corners = true;
        panel_overlap = 0;
        auto_hide = false;
        smart_auto_hide = false;

        start = [
          "control-center"
          "workspaces"
        ];
        center = [
          "privacy"
          "media"
          "clock"
          "widget"
        ];
        end = [
          "tray"
          "group:g1"
          "group:g4"
          "group:g2"
          "group:g3"
        ];

        capsule_group = [
          (capsuleGroup "g1" "end" 6.0 [
            "volume"
            "bluetooth"
          ])
          (capsuleGroup "g2" "end" 11.0 [
            "cpu"
            "temp"
            "Sep"
            "GPU"
            "TemperatureGPU"
            "Sep"
            "ram"
          ])
          (capsuleGroup "g3" "start" 6.0 [
            "network"
            "network_tx"
            "network_rx"
          ])
          (capsuleGroup "g4" "end" 6.0 [
            "battery"
            "brightness"
          ])
        ];
      };

      widget = {
        clock = {
          format = "{:%H:%M}";
          tooltip_format = "{:%A, %d %B %Y}";
        };
        media = {
          hide_when_no_media = true;
          title_scroll = "on_hover";
          max_length = 220;
        };
        GPU = {
          show_value = false;
          stat = "gpu_usage";
          type = "sysmon";
        };
        TemperatureGPU = {
          show_value = false;
          stat = "gpu_temp";
          type = "sysmon";
        };
        Sep = {
          interactive = false;
          text = "|";
          type = "text";
        };
        control-center = {
          color = "tertiary";
          glyph = "snowflake";
        };
        cpu = {
          glyph = "cpu";
          show_value = false;
        };
        privacy.hide_inactive = true;
        ram = {
          glyph = "article";
          show_value = false;
          stat = "ram_pct";
        };
        sysmon.stat = "gpu_usage";
        temp.show_value = false;
        widget.type = "nightwatch75/claude-cockpit:widget";
      };

      shell = {
        font_family = "FiraCode";
        panel.transparency_mode = "soft";
        screen_time_enabled = true;
        settings_show_advanced = true;
        polkit_agent = true;
        screenshot.annotate = true;
        umbriel_overview_type_to_launch_enabled = true;
      };
    };
  };
}
