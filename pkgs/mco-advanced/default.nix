{
  lib,
  stdenv,
  fetchurl,
  unzip,
  autoPatchelfHook,
  makeWrapper,
  gtk3,
  libsecret,
  libepoxy,
  fontconfig,
  libGL,
  makeDesktopItem,
  copyDesktopItems,
}:
stdenv.mkDerivation rec {
  pname = "mco-advanced";
  version = "1.13.0";

  src = fetchurl {
    url = "https://github.com/HDDen/meshcore-open/releases/download/9.5.3-mod-${version}/mcoa_1-13-0_linux.zip";
    hash = "sha256-DNNufxYEzvV0SeAQcmib7epBD4yxOhlzrLhDpKHX+uk=";
  };

  nativeBuildInputs = [
    unzip
    autoPatchelfHook
    makeWrapper
    copyDesktopItems
  ];
  buildInputs = [
    gtk3
    libsecret
    libepoxy
    fontconfig
    stdenv.cc.cc.lib
  ];
  runtimeDependencies = [ libGL ];

  desktopItems = [
    (makeDesktopItem {
      name = "mco-advanced";
      desktopName = "MeshCore Open Advanced";
      exec = "mco-advanced";
      icon = "mco-advanced";
      categories = [
        "Network"
        "InstantMessaging"
      ];
    })
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/opt/mco-advanced $out/bin
    cp -r . $out/opt/mco-advanced/
    addAutoPatchelfSearchPath $out/opt/mco-advanced/lib
    makeWrapper $out/opt/mco-advanced/mco_advanced $out/bin/mco-advanced \
      --prefix LD_LIBRARY_PATH : "$out/opt/mco-advanced/lib" \
      --add-flags '--data-dir="''${XDG_DATA_HOME:-$HOME/.local/share}/mcoa/userdata"'
    install -Dm444 data/flutter_assets/assets/images/mesh-icon.png \
      $out/share/icons/hicolor/512x512/apps/mco-advanced.png
    runHook postInstall
  '';

  meta = {
    description = "MeshCore Open Advanced client";
    homepage = "https://github.com/HDDen/meshcore-open";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "mco-advanced";
  };
}
