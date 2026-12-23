{ inputs, ... }:

{
  flake.modules.homeManager.spicetify =
    {
      config,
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

        theme = spicePkgs.themes.catppuccin;
        colorScheme = "macchiato";

        enabledExtensions = with spicePkgs.extensions; [
          adblock
          hidePodcasts
          shuffle
          fullAppDisplay
          keyboardShortcut
          loopyLoop
          playlistIcons
          volumePercentage
        ];

        enabledCustomApps = with spicePkgs.apps; [
          lyricsPlus
          marketplace
        ];
      };
    };
}
