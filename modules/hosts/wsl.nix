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
      nixos.base
      nixos.wsl
      nixos.security-tools

      {
        home-manager.backupFileExtension = "bak";
        home-manager.users.${username} =
          { config, ... }:
          {
            imports = [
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

  flake.modules.nixos.wsl = {
    nixpkgs = {
      hostPlatform = "x86_64-linux";
      config.allowUnfree = true;
    };

    networking.hostName = "nixos-wsl";

    wsl = {
      enable = true;
      defaultUser = username;
      useWindowsDriver = true;
      wslConf.automount.options = "metadata,uid=1000,gid=100,umask=22,fmask=11";
    };

    security.sudo.wheelNeedsPassword = false;

    system.stateVersion = "26.05";
  };
}
