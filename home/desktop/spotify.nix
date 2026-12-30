{
  inputs,
  pkgs,
  ...
}:
let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [ inputs.spicetify-nix.homeManagerModules.default ];

  programs.spicetify = {
    enable = true;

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
      #phraseToPlaylist

      skipStats
      songStats
      history
      wikify
      availabilityMap

      simpleBeautifulLyrics
    ];

    enabledCustomApps = with spicePkgs.apps; [
      newReleases
    ];
  };
}
