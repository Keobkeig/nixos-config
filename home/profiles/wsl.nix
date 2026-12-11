{ config, ... }:

{
  imports = [ ../rex.nix ];

  home.sessionVariables.NH_FLAKE = "path:${config.home.homeDirectory}/nixos-config";
}
