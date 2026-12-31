# The PC's Ubuntu WSL: standalone Home Manager on top of Ubuntu (no NixOS), so
# the Mac's zsh/p10k setup runs there too. The account is keobkeig, not rxue.
# Keyed by the bare username so a plain `home-manager switch --flake
# ~/nixos-config` finds it.
{ config, inputs, ... }:

let
  hm = config.flake.modules.homeManager;
in
{
  flake.homeConfigurations.keobkeig = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {
      system = "x86_64-linux";
      config.allowUnfree = true;
    };
    modules = [
      hm.base
      hm.catppuccin
      hm.auto-upgrade
      hm.ubuntu-wsl
    ];
  };

  flake.checks.x86_64-linux.ubuntu-wsl = config.flake.homeConfigurations.keobkeig.activationPackage;

  flake.modules.homeManager.ubuntu-wsl =
    { config, pkgs, ... }:
    {
      targets.genericLinux.enable = true;

      nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 14d";
      };

      home.packages = [
        inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code
        # Gaming vs working: freezes WSL GPU jobs while a game runs (pc-mode game|work|evict|status).
        (pkgs.writeShellScriptBin "pc-mode" (builtins.readFile ../../dotfiles/pc-mode/pc-mode.sh))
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

      home.username = "keobkeig";
      home.homeDirectory = "/home/keobkeig";
      sessionizer.paths = [
        "~/repos"
        "/mnt/d/code"
      ];

      # No keyring runs in WSL, so the libsecret helper from modules/home/git.nix can't store
      # HTTPS logins. Send github.com URLs over SSH instead.
      programs.git.settings.url."git@github.com:".insteadOf = "https://github.com/";

      home.sessionVariables.NH_FLAKE = "${config.home.homeDirectory}/nixos-config";
    };
}
