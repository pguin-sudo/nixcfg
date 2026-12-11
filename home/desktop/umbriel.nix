{
  config,
  lib,
  pkgs,
  ...
}:

let
  toml = pkgs.formats.toml { };
  browser = lib.escapeShellArg (config.home.sessionVariables.BROWSER or "firefox");
  scripts = lib.escapeShellArg "${config.xdg.configHome}/hypr/scripts";
  lockAndSuspend = "noctalia msg session lock-and-suspend";

  once = action: {
    inherit action;
    repeat = false;
  };
  spawn = command: once "spawn ${command}";
  noctalia = command: spawn "noctalia msg ${command}";
  media = repeat: command: {
    action = "spawn noctalia msg ${command}";
    allow_when_locked = true;
    inherit repeat;
  };

  directions = {
    H = "left";
    J = "down";
    K = "up";
    L = "right";
  };
  numbers = map toString (lib.range 1 10);
  keyFor = n: if n == "10" then "0" else n;
  struts = n: lib.genAttrs [ "left" "right" "top" "bottom" ] (_: n);
  animation = duration_ms: curve: { inherit duration_ms curve; };

  rotateOutput = pkgs.writeShellApplication {
    name = "umbriel-rotate-output";
    runtimeInputs = [
      pkgs.umbriel
      pkgs.jq
      pkgs.wlr-randr
      pkgs.libnotify
    ];
    text = ''
      output=$(umbriel outputs --json | jq -ce 'first(.[] | select(.focused and .enabled))')
      name=$(jq -r '.name' <<< "$output")
      transform=$(jq -r '.transform' <<< "$output")
      case "$transform" in
        normal|0) next=90 ;;
        90|1) next=180 ;;
        180|2) next=270 ;;
        270|3) next=normal ;;
        flipped|4) next=flipped-90 ;;
        flipped-90|5) next=flipped-180 ;;
        flipped-180|6) next=flipped-270 ;;
        flipped-270|7) next=flipped ;;
        *) exit 1 ;;
      esac
      wlr-randr --output "$name" --transform "$next"
      notify-send "$name" "$next"
    '';
  };
in
{
  home.packages = [ pkgs.umbriel ];

  xdg.portal = {
    extraPortals = [ pkgs.xdg-desktop-portal-umbriel ];
    config.umbriel = {
      default = [
        "umbriel"
        "gtk"
      ];
      "org.freedesktop.impl.portal.FileChooser" = [
        "termfilechooser"
        "umbriel"
        "gtk"
      ];
    };
  };

  xdg.configFile."umbriel/config.toml".source = toml.generate "umbriel-config.toml" {
    include.optional.files = [ "${config.xdg.configHome}/umbriel/noctalia.toml" ];

    general = {
      autostart = [ "noctalia" ];
      mod_key = "Super";
      xwayland = true;
      xwayland_native_resolution = true;
      show_cheatsheet = false;
      focus_on_activate = true;
    };

    events.lid_close = lockAndSuspend;

    input = {
      keyboard = {
        layout = "us,ru";
        options = "grp:win_space_toggle";
        repeat_delay = 200;
        repeat_rate = 40;
      };
      focus.follows_mouse = "sloppy";
      cursor = {
        theme = "Bibata-Modern-Ice";
        size = 24;
      };
      mouse = {
        sensitivity = 0.0;
        accel_profile = "flat";
      };
      touchpad = {
        tap = true;
        natural_scroll = true;
        disable_while_typing = false;
        sensitivity = 0.0;
        accel_profile = "flat";
      };
    };

    output."HDMI-A-1".workspaces = "global";

    layout = {
      mode = "dwindle";
      gap = 6;
      struts = struts 2;
      dwindle.preserve_split = true;
    };

    scratchpad = [
      {
        name = "special";
      }
    ];

    appearance = {
      prefer_no_csd = true;
      border_width = 2;
      corner_radius = 8;
      opaque_fullscreen = false;

      shadow = {
        enabled = true;
        softness = 60;
        offset_x = 1;
        offset_y = 2;
      };

      blur = {
        enabled = true;
        client_requests = false;
        optimized = false;
        radius = 3;
        passes = 3;
        noise = 0.0117;
        contrast = 1.0;
        brightness = 1.0;
        saturation = 1.1696;
      };
    };

    animation = {
      enabled = true;
      beziers = {
        md3_decel = [
          0.05
          0.7
          0.1
          1.0
        ];
        md3_accel = [
          0.3
          0.0
          0.8
          0.15
        ];
        menu_decel = [
          0.1
          1.0
          0.0
          1.0
        ];
      };
      windows_in = animation 600 "md3_decel" // {
        style = "popin";
        scale = 0.6;
      };
      windows_out = animation 600 "md3_accel" // {
        style = "popin";
        scale = 0.6;
      };
      windows_move = animation 600 "md3_decel";
      windows_resize = animation 600 "md3_decel";
      windows_opacity = animation 600 "md3_decel";
      border = animation 2000 "easeout";
      workspaces = animation 1400 "menu_decel" // {
        style = "slide";
      };
      scratchpad = animation 600 "md3_decel" // {
        dim = 0.2;
        blur = true;
      };
      # Noctalia animates its own layer surfaces.
      layers.enabled = false;
    };

    window_rule = [
      {
        blur = true;
        blur_optimized = false;
        blur_ignore_alpha = 0.01;
        opacity = 0.95;
      }
      {
        match.is_focused = false;
        opacity = 0.85;
      }
      {
        match.app_id = "^(org[.]telegram[.]desktop|TelegramDesktop|telegram-desktop|discord|vesktop)$";
        default_scratchpad = "special";
      }
      {
        match = {
          app_id = "^kitty$";
          title = "^termfilechooser$";
        };
        default_floating = true;
        default_floating_size_px = {
          width = 800;
          height = 600;
        };
        default_position = {
          anchor = "center";
          x = 0;
          y = 0;
        };
        border_width = 10;
      }
      {
        match.title = "(Picture-in-Picture|Picture in picture)";
        default_floating = true;
        default_pinned = true;
        default_maximize = false;
        default_floating_size_px = {
          width = 480;
          height = 270;
        };
        default_position = {
          anchor = "top_right";
          x = 20;
          y = 100;
        };
      }
      {
        match.app_id = "^(zen|zen-beta)$";
        opacity = 0.90;
      }
      {
        match.app_id = "^dev[.]noctalia[.]Noctalia$";
        opacity = 1.0;
        default_floating = true;
        default_floating_size_px = {
          width = 1020;
          height = 900;
        };
      }
      {
        match.app_id = "^dev[.]noctalia[.]UmbrielSharePicker$";
        opacity = 1.0;
        default_floating = true;
        default_floating_size_px = {
          width = 800;
          height = 600;
        };
      }
      {
        match.app_id = "^dev[.]noctalia[.]UmbrielShortcuts$";
        opacity = 1.0;
        default_floating = true;
        default_floating_size_px = {
          width = 940;
          height = 640;
        };
      }
    ];

    layer_rule = [
      {
        match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|desktop-widget-.*)$";
        blur = true;
        blur_ignore_alpha = 0.5;
        blur_popups = true;
      }
      {
        match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
        blur_optimized = false;
      }
    ];

    keybinds = {
      # Session
      "Mod+Shift+Delete" = spawn lockAndSuspend;
      "Mod+Delete" = spawn "systemctl poweroff";
      "Mod+Ctrl+Delete" = spawn "systemctl reboot";
      "Mod+Shift+Q" = once "session-quit";
      XF86PowerOff = spawn lockAndSuspend // {
        allow_when_locked = true;
      };

      # Windows (Mod+left/right mouse drag is built in)
      "Mod+F1" = once "cheatsheet-toggle";
      "Mod+Q" = once "window-close";
      "Mod+F" = once "window-toggle-fullscreen";
      "Mod+Shift+F" = once "window-toggle-maximize";
      "Mod+W" = once "window-toggle-floating";
      "Mod+Shift+P" = once "window-toggle-pinned";
      "Alt+Tab" = noctalia "window-switcher hold";
      "Alt+Shift+Tab" = noctalia "window-switcher hold reverse";
      "Mod+Left" = "window-modify-primary-extent -0.02";
      "Mod+Right" = "window-modify-primary-extent 0.02";
      "Mod+Up" = "window-modify-secondary-extent -0.04";
      "Mod+Down" = "window-modify-secondary-extent 0.04";

      # Workspaces
      "Mod+WheelDown" = once "workspace-next";
      "Mod+WheelUp" = once "workspace-previous";
      "Mod+grave" = once "workspace-previous";
      "Mod+Shift+grave" = once "window-move-to-workspace-silent-previous";
      "Mod+S" = once "scratchpad-toggle special";
      "Mod+Shift+S" = once "window-toggle-scratchpad special";

      # Noctalia
      "Mod+P" = noctalia "screenshot-region";
      "Mod+Shift+W" = noctalia "wallpaper-next";
      "Mod+V" = noctalia "panel-toggle clipboard";
      "Mod+A" = once "overview-toggle";
      #"Mod+A" = noctalia "panel-toggle launcher";
      "Mod+Comma" = noctalia "settings-toggle";
      "Mod+C" = noctalia "panel-toggle control-center";

      # Applications
      "Mod+T" = spawn "kitty";
      "Mod+Shift+T" = spawn "Telegram";
      "Mod+B" = spawn browser;
      "Mod+Shift+B" = spawn "${browser} -P I2P";
      "Mod+E" = spawn "kitty -e yazi";
      "Mod+Z" = spawn "zeditor";
      "Mod+N" = spawn ''kitty -e zsh -ic "notepad"'';
      "Mod+U" = spawn "bash ${scripts}/rgb_sync.sh";
      "Mod+Shift+XF86TouchpadOff" = spawn "bash ${scripts}/random-sound.sh";
      XF86Launch1 = spawn ''kitty -e zsh -ic "rebuild"'';
      "Mod+R" = spawn "${lib.getExe rotateOutput}";
      "Ctrl+Shift+Escape" = spawn "kitty -e btop";

      # Multimedia
      XF86AudioPlay = media false "media toggle";
      XF86AudioPause = media false "media toggle";
      XF86AudioNext = media false "media next";
      XF86AudioPrev = media false "media previous";
      XF86AudioMute = media false "volume-mute";
      XF86AudioLowerVolume = media true "volume-down 2";
      XF86AudioRaiseVolume = media true "volume-up 2";
      XF86MonBrightnessUp = media true "brightness-up";
      XF86MonBrightnessDown = media true "brightness-down";
      XF86AudioMicMute = media false "mic-mute";
    }
    // lib.listToAttrs (
      lib.concatLists (
        lib.mapAttrsToList (key: direction: [
          (lib.nameValuePair "Mod+${key}" "window-focus-${direction}")
          (lib.nameValuePair "Mod+Shift+${key}" "window-move-${direction}")
        ]) directions
      )
    )
    // lib.listToAttrs (
      lib.concatMap (n: [
        (lib.nameValuePair "Mod+${keyFor n}" (once "workspace-switch ${n} --create"))
        (lib.nameValuePair "Mod+Shift+${keyFor n}" (once "window-move-to-workspace-silent ${n} --create"))
      ]) numbers
    );
  };
}
