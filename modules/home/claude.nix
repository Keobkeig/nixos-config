{
  flake.modules.homeManager.base =
    {
      config,
      lib,
      pkgs,
      ...
    }:

    {
      # One CLAUDE.md for every machine, editable in the repo (not a store copy).
      home.file.".claude/CLAUDE.md".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/dotfiles/claude/CLAUDE.md";

      # Where the PC's jobs drop their reports (`rex cp report.md mac:pc-inbox/`).
      home.file."pc-inbox/.keep" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin { text = ""; };
    };
}
