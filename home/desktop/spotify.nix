{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  output = "${config.xdg.configHome}/noctalia/generated/spotify.json";

  template = pkgs.writeText "spotify.json.template" ''
    { "text": "{{ colors.on_surface.default.hex_stripped }}",
        "subtext": "{{ colors.on_surface_variant.default.hex_stripped }}",
        "main": "{{ colors.surface.default.hex_stripped }}",
        "main-elevated": "{{ colors.surface_container.default.hex_stripped }}",
        "highlight": "{{ colors.surface_container_high.default.hex_stripped }}",
        "highlight-elevated": "{{ colors.surface_container_highest.default.hex_stripped }}",
        "sidebar": "{{ colors.surface_container_low.default.hex_stripped }}",
        "player": "{{ colors.surface_container_low.default.hex_stripped }}",
        "card": "{{ colors.surface_container.default.hex_stripped }}",
        "shadow": "{{ colors.shadow.default.hex_stripped }}",
        "selected-row": "{{ colors.on_surface.default.hex_stripped }}",
        "button": "{{ colors.primary.default.hex_stripped }}",
        "button-active": "{{ colors.primary.default.hex | lighten 8 | replace: "#", "" }}",
        "button-disabled": "{{ colors.outline.default.hex_stripped }}",
        "tab-active": "{{ colors.surface_container_high.default.hex_stripped }}",
        "notification": "{{ colors.tertiary.default.hex_stripped }}",
        "notification-error": "{{ colors.error.default.hex_stripped }}",
        "misc": "{{ colors.outline_variant.default.hex_stripped }}",
        "accent": "{{ colors.primary.default.hex_stripped }}",
        "accent-active": "{{ colors.primary.default.hex | lighten 8 | replace: "#", "" }}",
        "accent-inactive": "{{ colors.surface.default.hex_stripped }}",
        "banner": "{{ colors.primary.default.hex_stripped }}",
        "border-active": "{{ colors.primary.default.hex_stripped }}",
        "border-inactive": "{{ colors.outline_variant.default.hex_stripped }}",
        "header": "{{ colors.outline.default.hex_stripped }}",
        "main-transition": "{{ colors.surface_container_lowest.default.hex_stripped }}",
        "play-button": "{{ colors.primary.default.hex_stripped }}",
        "play-button-active": "{{ colors.primary.default.hex | lighten 8 | replace: "#", "" }}",
        "progress-fg": "{{ colors.primary.default.hex_stripped }}",
        "progress-bg": "{{ colors.surface_container_highest.default.hex_stripped }}",
        "heart": "{{ colors.error.default.hex_stripped }}",
        "pagelink-active": "{{ colors.primary.default.hex_stripped }}",
        "radio-btn-active": "{{ colors.primary.default.hex_stripped }}"
      }
  '';

  server = pkgs.writeText "spotify-palette.py" ''
    import json
    import re
    import sys
    from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
    from pathlib import Path

    palette = Path(sys.argv[1])


    class Handler(BaseHTTPRequestHandler):
        def do_GET(self):
            if self.path != "/palette.json":
                return self.send_error(404)
            try:
                colors = json.loads(palette.read_text())
                if not isinstance(colors, dict) or not {"main", "text", "button"} <= colors.keys():
                    raise ValueError
                for key, value in colors.items():
                    if not re.fullmatch("[a-z0-9-]+", key) or not re.fullmatch("[a-fA-F0-9]{6}", value):
                        raise ValueError
            except (OSError, ValueError, TypeError):
                return self.send_error(503, "Palette unavailable")
            body = json.dumps(colors).encode()
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Access-Control-Allow-Origin", "*")
            self.send_header("Cache-Control", "no-store")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def log_request(self, *args):
            pass


    ThreadingHTTPServer(("127.0.0.1", 39761), Handler).serve_forever()
  '';

  extension = pkgs.writeTextDir "noctalia-palette.js" ''
    (() => {
      if (window.__noctaliaPalette) return;
      window.__noctaliaPalette = true;
      const style = document.createElement("style");
      style.id = "noctalia-colors";
      const key = "noctalia:enabled";
      let enabled = localStorage.getItem(key) !== "0";
      let warned = false;

      function menu() {
        if (!window.Spicetify?.Menu?.Item) return setTimeout(menu, 1000);
        new Spicetify.Menu.Item("Noctalia colors", enabled, item => {
          enabled = !enabled;
          localStorage.setItem(key, enabled ? "1" : "0");
          item.setState(enabled);
          if (enabled) document.head.appendChild(style);
          else style.remove();
        }).register();
      }

      async function update() {
        try {
          const response = await fetch("http://127.0.0.1:39761/palette.json", {
            cache: "no-store", credentials: "omit", redirect: "error",
            signal: AbortSignal.timeout(3500)
          });
          if (!response.ok) throw Error(response.statusText);
          const colors = await response.json();
          const rules = [];
          for (const [name, hex] of Object.entries(colors)) {
            if (!/^[a-z0-9-]+$/.test(name) || typeof hex !== "string" ||
                !/^[0-9a-f]{6}$/i.test(hex)) throw Error("Invalid palette");
            const rgb = hex.match(/../g).map(x => parseInt(x, 16)).join(",");
            rules.push("--spice-" + name + ":#" + hex + "!important;",
              "--spice-rgb-" + name + ":" + rgb + "!important;");
          }
          const css = ":root {" + rules.join("") + "}";
          if (style.textContent !== css) style.textContent = css;
          if (enabled && !style.isConnected) document.head.appendChild(style);
          warned = false;
        } catch (error) {
          if (!warned) console.warn("Noctalia palette unavailable", error);
          warned = true;
        } finally {
          setTimeout(update, 5000);
        }
      }

      menu();
      update();
    })();
  '';
in
{
  imports = [ inputs.spicetify-nix.homeManagerModules.default ];

  programs.noctalia.settings.theme.templates.user.spotify_palette = {
    enabled = true;
    input_path = "${template}";
    output_path = output;
  };

  programs.spicetify = {
    enable = true;
    theme = spicePkgs.themes.default // {
      replaceColors = true;
    };

    enabledCustomApps = with spicePkgs.apps; [
      newReleases
    ];

    enabledExtensions = with spicePkgs.extensions; [
      hidePodcasts
      adblock
      fullAlbumDate
      madeForYouShortcut
      coverAmbience
      # formatColors

      keyboardShortcut
      powerBar
      goToSong
      playingSource
      extendedCopy

      shuffle
      groupSession

      trashbin
      aiBandBlocker

      queueTime

      listPlaylistsWithSong
      playlistIntersection
      savePlaylists
      allOfArtist
      sortPlay
      featureShuffle
      # phraseToPlaylist

      skipStats
      songStats
      history
      wikify
      availabilityMap

      simpleBeautifulLyrics
      {
        src = extension;
        name = "noctalia-palette.js";
      }
    ];
  };

  systemd.user.services.noctalia-spotify = {
    Unit.Description = "Noctalia palette for Spotify";
    Install.WantedBy = [ "default.target" ];
    Service = {
      ExecStart = "${pkgs.python3}/bin/python3 ${server} ${lib.escapeShellArg output}";
      Restart = "on-failure";
      RestartSec = 5;
      NoNewPrivileges = true;
      RestrictAddressFamilies = [ "AF_INET" ];
    };
  };
}
