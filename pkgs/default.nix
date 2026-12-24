{ pkgs, ... }: {
  plight = pkgs.callPackage ./plight { };
  prismlauncher-cracked = pkgs.callPackage ./prismlauncher-cracked { };
  lampa-desktop = pkgs.callPackage ./lampa-desktop { };
}
