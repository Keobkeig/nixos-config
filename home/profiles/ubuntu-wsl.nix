{ config, pkgs, ... }:

# The PC's Ubuntu WSL: Home Manager without NixOS underneath.
{
  targets.genericLinux.enable = true;

  home.packages = [
    pkgs.claude-code
    # The Windows Rex CLI, so WSL can reach the PC's Rex server and other hosts (-S mac).
    (pkgs.writeShellScriptBin "rex" ''
      # rex.exe resolves /abs paths against the Windows cwd (C:\ under /mnt/c), so hand it
      # Windows paths for local files. Arguments after -- run remotely and are left alone.
      args=()
      remote=
      for a in "$@"; do
        [[ $a == -- ]] && remote=1
        if [[ -z $remote && $a == /* && -e $(dirname "$a") ]]; then
          a=$(wslpath -w "$a" 2>/dev/null || printf %s "$a")
        fi
        args+=("$a")
      done
      exec "/mnt/c/Program Files/Rex Server/rex.exe" "''${args[@]}"
    '')
  ];

  home.sessionVariables.NH_FLAKE = "${config.home.homeDirectory}/nixos-config";
}
