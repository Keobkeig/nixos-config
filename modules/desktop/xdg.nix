{
  flake.modules.nixos.xdg =
    { config, pkgs, ... }:

    {
      # XDG Portal for Wayland
      xdg.portal = {
        enable = true;
        wlr.enable = true;
        extraPortals = with pkgs; [
          xdg-desktop-portal-gtk
          # The niri block below lists "gnome" as its first default, but this portal
          # was never installed, so that fallback could not resolve.
          xdg-desktop-portal-gnome
        ];
        config = {
          common = {
            default = [ "gtk" ];
          };
          niri = {
            default = [
              "gnome"
              "gtk"
            ];
            "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
            "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
          };
        };
      };
    };
}
