# Machines apply what's on master by themselves. The GitHub Action
# (.github/workflows/update.yml) refreshes flake.lock daily and pushes it only
# after every host evaluates and the Mac builds; this pulls it and switches.
#
# Skipped, with a log line, when ~/nixos-config is on another branch or the
# pull can't fast-forward (local commits or conflicting edits): that is you
# working on the config, and it's left alone.
{ config, ... }:

let
  inherit (config) username;

  # `as` runs git as the repo's owner (the Mac's job runs as root).
  pull = git: as: ''
    repo="$HOME_DIR/nixos-config"
    branch=$(${as} ${git} -C "$repo" branch --show-current)
    if [ "$branch" != master ]; then
      echo "$(date): on '$branch', not master; skipping"
      exit 0
    fi
    ${as} ${git} -C "$repo" pull --ff-only --quiet
  '';
in
{
  flake.modules.darwin.auto-upgrade =
    { pkgs, ... }:
    {
      launchd.daemons.nixos-config-upgrade = {
        script = ''
          set -eu
          HOME_DIR=/Users/${username}
          ${pull "${pkgs.git}/bin/git" "/usr/bin/sudo -u ${username} -H"}
          /run/current-system/sw/bin/darwin-rebuild switch --flake "$repo"
          echo "$(date): switched to $(${pkgs.git}/bin/git -C "$repo" rev-parse --short HEAD)"
          # Home Manager's nix.gc runs as the user and can't drop root's system
          # generations, so they piled up; this keeps two weeks of them.
          nix-collect-garbage --delete-older-than 14d
        '';
        serviceConfig = {
          # launchd runs a missed calendar job when the Mac wakes.
          StartCalendarInterval = [
            {
              Hour = 5;
              Minute = 0;
            }
          ];
          StandardOutPath = "/var/log/nixos-config-upgrade.log";
          StandardErrorPath = "/var/log/nixos-config-upgrade.log";
          EnvironmentVariables.PATH = "/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin:/usr/bin:/bin:/usr/sbin:/sbin";
        };
      };
    };

  flake.modules.homeManager.auto-upgrade =
    { config, pkgs, ... }:
    {
      systemd.user.services.nixos-config-upgrade = {
        Unit.Description = "Pull ~/nixos-config master and switch Home Manager";
        Service = {
          Type = "oneshot";
          Environment = "PATH=/nix/var/nix/profiles/default/bin:/usr/bin:/bin";
          ExecStart = toString (
            pkgs.writeShellScript "nixos-config-upgrade" ''
              set -eu
              HOME_DIR=${config.home.homeDirectory}
              ${pull "${pkgs.git}/bin/git" ""}
              ${config.programs.home-manager.package}/bin/home-manager switch -b bak --flake "$repo"
            ''
          );
        };
      };
      systemd.user.timers.nixos-config-upgrade = {
        Unit.Description = "Daily nixos-config upgrade";
        Timer = {
          OnCalendar = "daily";
          # Catch up after the WSL VM was off.
          Persistent = true;
          RandomizedDelaySec = "1h";
        };
        Install.WantedBy = [ "timers.target" ];
      };
    };
}
