{ config, ... }:

{
  # One CLAUDE.md for every machine, editable in the repo (not a store copy).
  home.file.".claude/CLAUDE.md".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/dotfiles/claude/CLAUDE.md";
}
