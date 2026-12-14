{ config, pkgs, ... }:

# The PC's Ubuntu WSL: Home Manager without NixOS underneath.
{
  targets.genericLinux.enable = true;

  home.packages = [
    pkgs.claude-code
    # The Windows Rex CLI, so WSL can reach the PC's Rex server and other hosts (-S mac).
    (pkgs.writeShellScriptBin "rex" ''exec "/mnt/c/Program Files/Rex Server/rex.exe" "$@"'')
  ];

  home.sessionVariables.NH_FLAKE = "${config.home.homeDirectory}/nixos-config";
}
