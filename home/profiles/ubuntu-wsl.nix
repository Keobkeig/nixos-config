{ config, pkgs, ... }:

# The PC's Ubuntu WSL: Home Manager without NixOS underneath.
{
  targets.genericLinux.enable = true;

  home.packages = [ pkgs.claude-code ];

  home.sessionVariables.NH_FLAKE = "${config.home.homeDirectory}/nixos-config";
}
