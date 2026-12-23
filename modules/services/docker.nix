{
  flake.modules.nixos.docker =
    { config, pkgs, ... }:

    {
      # Docker daemon
      virtualisation.docker = {
        enable = true;
        autoPrune = {
          enable = true;
          dates = "weekly";
          flags = [ "--all" ];
        };
      };

      # The docker group is added in modules/hosts/workstation via extraGroups.
    };
}
