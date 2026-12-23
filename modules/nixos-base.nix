# Every NixOS host: the user account, Nix settings, and Home Manager wired in
# with the shared `base` aspect. Hosts add their own groups and HM aspects.
{ config, inputs, ... }:

let
  inherit (config) username;
in
{
  flake.modules.nixos.base =
    { pkgs, ... }:
    {
      imports = [ inputs.home-manager.nixosModules.home-manager ];

      time.timeZone = "America/New_York";
      i18n.defaultLocale = "en_US.UTF-8";

      users.users.${username} = {
        isNormalUser = true;
        # Keep the Rex user service (modules/home/rex.nix) running while logged out.
        linger = true;
        description = username;
        extraGroups = [ "wheel" ];
        shell = pkgs.zsh;
      };

      # Matches users.users.<user>.shell; Home Manager owns the config.
      programs.zsh.enable = true;

      nix = {
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          auto-optimise-store = true;
        };

        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 14d";
        };
      };

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        users.${username}.imports = [ config.flake.modules.homeManager.base ];
      };
    };
}
