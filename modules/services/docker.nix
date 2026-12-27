{ config, ... }:

{
  flake.modules.nixos.docker =
    { ... }:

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

      users.users.${config.username}.extraGroups = [ "docker" ];
    };
}
