{
  flake.modules.homeManager.zed =
    { config, ... }:
    {
      xdg.configFile."zed/settings.json".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/dotfiles/zed/settings.json";
    };
}
