{
  config,
  lib,
  pkgs,
  ...
}:

let
  # BROWSER is an executable; desktop IDs may differ from executable names.
  browser = config.home.sessionVariables.BROWSER or "firefox";
  browserDesktopFile =
    {
      chromium = "chromium-browser.desktop";
      brave = "brave-browser.desktop";
    }
    .${browser} or "${browser}.desktop";

  associate = desktop: types: lib.genAttrs types (_: [ desktop ]);
in
{
  home.packages = with pkgs; [
    xdg-utils
    shared-mime-info
  ];

  xdg = {
    enable = true;

    localBinInPath = true;

    userDirs = {
      enable = true;
      createDirectories = true;
      desktop = "${config.home.homeDirectory}/Desktop";
      download = "${config.home.homeDirectory}/Downloads";
      publicShare = "${config.home.homeDirectory}/Public";
      documents = "${config.home.homeDirectory}/Documents";
      music = "${config.home.homeDirectory}/Music";
      pictures = "${config.home.homeDirectory}/Photos";
      videos = "${config.home.homeDirectory}/Video";
      templates = "${config.home.homeDirectory}/Templates";
    };

    portal = {
      enable = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-termfilechooser
        xdg-desktop-portal-gtk
      ];
      config.common = {
        default = [ "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [
          "termfilechooser"
          "gtk"
        ];
      };
    };

    configFile."xdg-desktop-portal-termfilechooser/config".text = ''
      [filechooser]
      cmd=${pkgs.xdg-desktop-portal-termfilechooser}/share/xdg-desktop-portal-termfilechooser/yazi-wrapper.sh
      default_dir=${config.home.homeDirectory}
      env=TERMCMD=${lib.getExe pkgs.kitty} --title termfilechooser -e
      open_mode=suggested
      save_mode=suggested
    '';

    desktopEntries = {
      yazi = {
        name = "Yazi";
        genericName = "File Manager";
        comment = "Terminal file manager";
        exec = "kitty --title yazi -e yazi %f";
        terminal = false;
        icon = "yazi";
        categories = [
          "System"
          "FileManager"
        ];
        mimeType = [ "inode/directory" ];
      };
      nvim-terminal = {
        name = "Neovim";
        genericName = "Text Editor";
        exec = "kitty -e nvim %F";
        terminal = false;
        icon = "nvim";
        categories = [
          "Utility"
          "TextEditor"
        ];
        mimeType = [ "text/plain" ];
      };
    };

    mimeApps = {
      enable = true;
      defaultApplications = {
        "inode/directory" = [ "yazi.desktop" ];
      }
      // associate browserDesktopFile [
        "x-scheme-handler/http"
        "x-scheme-handler/https"
        "text/html"
        "application/xhtml+xml"
        "application/pdf"
      ]
      // associate "swayimg.desktop" [
        "image/jpeg"
        "image/png"
        "image/gif"
        "image/webp"
        "image/tiff"
        "image/bmp"
        "image/svg+xml"
        "image/vnd.microsoft.icon"
        "image/x-icon"
      ]
      // associate "onlyoffice-desktopeditors.desktop" [
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
        "application/vnd.openxmlformats-officedocument.presentationml.presentation"
        "application/msword"
        "application/vnd.ms-excel"
        "application/vnd.ms-powerpoint"
        "application/vnd.oasis.opendocument.text"
        "application/vnd.oasis.opendocument.spreadsheet"
        "application/vnd.oasis.opendocument.presentation"
      ]
      // associate "nvim-terminal.desktop" [
        "text/plain"
        "text/x-c"
        "text/x-c++"
        "text/x-python"
        "text/x-shellscript"
        "application/x-shellscript"
        "text/markdown"
        "text/x-diff"
        "application/yaml"
        "application/x-yaml"
        "text/yaml"
        "application/json"
        "application/toml"
      ]
      // associate "vlc.desktop" [
        "video/mp4"
        "video/x-matroska"
        "video/webm"
        "video/mpeg"
        "video/quicktime"
        "video/x-msvideo"
        "video/x-flv"
        "video/x-ms-wmv"
        "video/ogg"
      ];
    };
  };
}
