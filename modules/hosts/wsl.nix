# NixOS-WSL (integrated Home Manager, CLI-only).
{ config, inputs, ... }:

let
  inherit (config) username;
  nixos = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
in
{
  flake.nixosConfigurations.wsl = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      inputs.nixos-wsl.nixosModules.default
      nixos.wsl
      nixos.security-tools

      inputs.home-manager.nixosModules.home-manager
      {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.backupFileExtension = "bak";
        home-manager.users.${username} =
          { config, ... }:
          {
            imports = [
              hm.base
              hm.catppuccin
              hm.rex
            ];
            sessionizer.paths = [ "~/repos" ];
            home.sessionVariables.NH_FLAKE = "path:${config.home.homeDirectory}/nixos-config";
          };
      }
    ];
  };

  flake.checks.x86_64-linux.wsl = config.flake.nixosConfigurations.wsl.config.system.build.toplevel;

  flake.modules.nixos.wsl =
    { pkgs, ... }:
    {
      nixpkgs = {
        hostPlatform = "x86_64-linux";
        config.allowUnfree = true;
      };

      networking.hostName = "nixos-wsl";
      time.timeZone = "America/New_York";
      i18n.defaultLocale = "en_US.UTF-8";

      wsl = {
        enable = true;
        defaultUser = username;
        useWindowsDriver = true;
        wslConf.automount.options = "metadata,uid=1000,gid=100,umask=22,fmask=11";
      };

      users.users.${username} = {
        isNormalUser = true;
        # Keep the Rex user service (modules/home/rex.nix) running while logged out.
        linger = true;
        description = username;
        extraGroups = [ "wheel" ];
        shell = pkgs.zsh;
      };

      programs.zsh.enable = true;
      security.sudo.wheelNeedsPassword = false;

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

      system.stateVersion = "26.05";
    };
}
