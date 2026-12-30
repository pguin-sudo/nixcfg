{ config, pkgs, ... }:
let
  wallpapers = "${config.home.homeDirectory}/Wallpapers";
  wallpaper = "${wallpapers}/catppuccin/Dark forest.jpg";
  cfg = config.xdg.configHome;

  # Logical dimensions at scale 1.
  outputs = {
    HDMI-A-1 = {
      width = 1920.0;
      height = 1080.0;
      boxWidth = 720.0;
    };
    eDP-1 = {
      width = 1920.0;
      height = 1200.0;
      boxWidth = 810.0;
    };
  };

  loginBoxId = output: "lockscreen-login-box@${output}";
  loginBox =
    output:
    let
      inherit (outputs.${output}) width height boxWidth;
      boxHeight = 196.0;
      bottom = 24.0;
    in
    {
      inherit output;
      type = "login_box";
      enabled = true;
      box_height = boxHeight;
      box_width = boxWidth;
      placement_width = width;
      placement_height = height;
      cx = width / 2.0;
      cy = height - (boxHeight / 2.0) - bottom;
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
    };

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

  groups = [
    (capsuleGroup "audio" "end" 6.0 [
      "volume"
      "bluetooth"
    ])
    (capsuleGroup "power" "end" 6.0 [
      "battery"
      "brightness"
    ])
    (capsuleGroup "hardware" "end" 11.0 [
      "cpu"
      "temp"
      "Sep"
      "GPU"
      "TemperatureGPU"
      "Sep"
      "ram"
    ])
    (capsuleGroup "network" "start" 6.0 [
      "network"
      "network_tx"
      "network_rx"
    ])
  ];
in
{
  home.packages = with pkgs; [
    adw-gtk3
    libsForQt5.qt5ct
    qt6Packages.qt6ct
  ];

  xdg.configFile."cava/config".text = ''
    [color]
    theme = "noctalia"
  '';

  xdg.configFile."noctalia/palettes/Catppuccin Mocha.json".text = builtins.toJSON {
    version = 2;
    base = "Catppuccin";
    dark = {
      primary = "#cba6f7";
      on_primary = "#11111b";
      secondary = "#89b4fa";
      on_secondary = "#11111b";
      tertiary = "#94e2d5";
      on_tertiary = "#11111b";
      error = "#f38ba8";
      on_error = "#11111b";
      surface = "#1e1e2e";
      on_surface = "#cdd6f4";
      surface_container = "#313244";
      on_surface_variant = "#bac2de";
      outline_variant = "#585b70";
      hover = "#45475a";
      on_hover = "#cdd6f4";
      terminal = {
        background = "#1e1e2e";
        foreground = "#cdd6f4";
        cursor = "#f5e0dc";
        cursor_text = "#1e1e2e";
        selection_bg = "#585b70";
        selection_fg = "#cdd6f4";
        normal = {
          black = "#45475a";
          red = "#f38ba8";
          green = "#a6e3a1";
          yellow = "#f9e2af";
          blue = "#89b4fa";
          magenta = "#f5c2e7";
          cyan = "#94e2d5";
          white = "#bac2de";
        };
        bright = {
          black = "#585b70";
          red = "#f37799";
          green = "#89d88b";
          yellow = "#ebd391";
          blue = "#74a8fc";
          magenta = "#f2aede";
          cyan = "#6bd7ca";
          white = "#a6adc8";
        };
      };
    };
  };

  programs.noctalia = {
    enable = true;
    systemd.enable = false;

    settings = {
      theme = {
        mode = "dark";
        source = "custom";
        custom_palette = "Catppuccin Mocha";
        builtin = "Catppuccin";
        community_palette = "Gruvbox Material";
        wallpaper_scheme = "m3-content";

        templates = {
          enable_builtin_templates = true;
          builtin_ids = [
            "btop"
            "cava"
            "gtk3"
            "gtk4"
            "qt"
            "umbriel"
          ];

          enable_community_templates = true;
          community_ids = [
            "codex"
            "zen-browser"
            "discord"
            "telegram"
            "blender"
            "obsidian"
            "zed"
            "prismlauncher"
            "steam"
            "fastfetch"
            "obs"
            "qbittorrent"
            "bat"
            "eza"
            "fzf"
            "starship"
            "yazi"
          ];

          user = {
            kitty = {
              enabled = true;
              input_path = "${config.programs.noctalia.package}/share/noctalia/assets/templates/kitty/kitty.conf";
              output_path = "${cfg}/noctalia/generated/kitty-colors.conf";
              post_hook = "${pkgs.procps}/bin/pkill -USR1 -x kitty || true";
            };
            neovim = {
              enabled = true;
              input_path = "${../resources/noctalia-templates/nvim-matugen.lua}";
              output_path = "${cfg}/nvim/lua/matugen.lua";
              post_hook = "${pkgs.procps}/bin/pkill -USR1 -x nvim || true";
            };
            tmux = {
              enabled = true;
              input_path = "${../resources/noctalia-templates/tmux-colors.conf}";
              output_path = "${cfg}/tmux/noctalia-colors.conf";
              post_hook = ''${pkgs.tmux}/bin/tmux source-file "${cfg}/tmux/noctalia-colors.conf" >/dev/null 2>&1 || true'';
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
        ];
      };

      lockscreen_widgets = {
        enabled = true;
        schema_version = 2;
        widget_order = map loginBoxId (builtins.attrNames outputs);
        grid = {
          cell_size = 16;
          major_interval = 4;
          visible = true;
        };
        widget = builtins.listToAttrs (
          map (output: {
            name = loginBoxId output;
            value = loginBox output;
          }) (builtins.attrNames outputs)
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
        ];
        end = [ "tray" ] ++ map (group: "group:${group.id}") groups;
        capsule_group = groups;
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
      };

      shell = {
        font_family = "FiraCode";
        panel.transparency_mode = "soft";
        screen_time_enabled = true;
        settings_show_advanced = true;
        polkit_agent = true;
        screenshot.annotate = true;
        umbriel_overview_type_to_launch_enabled = true;
        umbriel_overview_close_on_launch_enabled = true;
      };
    };
  };
}
