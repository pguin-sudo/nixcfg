{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    ./cli
    ./desktop
    ./packages
  ];

  home = {
    username = "pguin";
    homeDirectory = lib.mkDefault "/home/${config.home.username}";
    stateVersion = "26.05";

    packages = [
      inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    sessionVariables = {
      BROWSER = "zen-beta";
      EDITOR = "nvim";
      VISUAL = "nvim";
      #VISUAL = "zeditor";
    };
  };

  programs = {
    home-manager.enable = true;

    git = {
      enable = true;
      lfs.enable = true;

      settings = {
        user.name = "PGuin";
        user.email = "138515193+pguin-sudo@users.noreply.github.com";
        pull.rebase = true;
      };
    };

    gh = {
      enable = true;
      gitCredentialHelper.enable = true;
    };
  };
}
