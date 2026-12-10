{ lib, pkgs, ... }:
{
  home.packages = with pkgs; [
    wl-clipboard
    wtype
    pamixer
    pavucontrol
    playerctl
    brightnessctl
    kdePackages.kdeconnect-kde
    libnotify
    swayimg
    wev
    bibata-cursors
  ];

  home.sessionVariables = {
    XCURSOR_THEME = lib.mkDefault "Bibata-Modern-Ice";
    XCURSOR_SIZE = lib.mkDefault "24";
    GTK_THEME = lib.mkDefault "Nightfox-Dark";
    NIXOS_OZONE_WL = lib.mkDefault "1";
    QT_QPA_PLATFORMTHEME = lib.mkDefault "qt6ct";
    QT_QPA_PLATFORMTHEME_QT6 = lib.mkDefault "qt6ct";
  };

  home.file."Wallpapers" = {
    source = ../resources/Wallpapers;
    recursive = true;
  };
}
