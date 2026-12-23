{
  flake.modules.nixos.niri =
    { config, pkgs, ... }:

    {
      # Enable niri window manager
      programs.niri.enable = true;

      # XWayland support via xwayland-satellite
      environment.systemPackages = with pkgs; [
        xwayland-satellite
        wl-clipboard
        xdg-utils
        # Bound to XF86MonBrightness{Up,Down} in dotfiles/niri/config.kdl but was
        # never installed. (wpctl, also bound there, comes from wireplumber via
        # services.pipewire.)
        brightnessctl
      ];

      # Session environment
      environment.sessionVariables = {
        XDG_CURRENT_DESKTOP = "niri";
        XDG_SESSION_DESKTOP = "niri";
        XDG_SESSION_TYPE = "wayland";
      };
    };

  flake.modules.homeManager.niri =
    { config, pkgs, ... }:
    {
      home.packages = with pkgs; [
        wl-clipboard
        xclip
      ];

      xdg.configFile."niri/config.kdl".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/dotfiles/niri/config.kdl";
    };
}
