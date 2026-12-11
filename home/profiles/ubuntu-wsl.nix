{ config, ... }:

# The PC's Ubuntu WSL: Home Manager without NixOS underneath.
{
  targets.genericLinux.enable = true;

  home.sessionVariables.NH_FLAKE = "${config.home.homeDirectory}/nixos-config";
}
