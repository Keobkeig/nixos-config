# macOS (nix-darwin with Home Manager as a module). Keyed by hostname so
# `nh darwin switch` / `darwin-rebuild` need no -H flag.
{ config, inputs, ... }:

let
  inherit (config) username;
  hm = config.flake.modules.homeManager;
in
{
  flake.darwinConfigurations.richie-mpb = inputs.nix-darwin.lib.darwinSystem {
    modules = [
      config.flake.modules.darwin.richie-mpb
      config.flake.modules.darwin.auto-upgrade
      config.flake.modules.darwin.apps
      inputs.determinate.darwinModules.default

      inputs.home-manager.darwinModules.home-manager
      {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        # Standalone HM already owns some of these paths; back them up rather
        # than failing activation (cf. the lazygit config clobber).
        home-manager.backupFileExtension = "bak";
        home-manager.users.${username} = hm.richie-mpb;
      }
    ];
  };

  # Covers Home Manager too: it runs as a nix-darwin module.
  flake.checks.aarch64-darwin.darwin-system = config.flake.darwinConfigurations.richie-mpb.system;

  flake.modules.darwin.richie-mpb =
    { ... }:
    {
      nixpkgs.hostPlatform = "aarch64-darwin";
      nixpkgs.config.allowUnfree = true;

      # gitstatus (powerlevel10k's git backend) bundles an old libgit2 that newer
      # clang rejects. Drop this once https://github.com/NixOS/nixpkgs/pull/609150
      # reaches nixos-unstable.
      nixpkgs.overlays = [
        (_final: prev: {
          gitstatus = prev.gitstatus.override {
            callPackage =
              path: args:
              (prev.callPackage path args).overrideAttrs (old: {
                env = (old.env or { }) // {
                  NIX_CFLAGS_COMPILE = (old.env.NIX_CFLAGS_COMPILE or "") + " -Wno-error=incompatible-pointer-types";
                };
              });
          };
        })
      ];

      # Determinate owns the Nix install and daemon, and nix-darwin wants to as
      # well. This is the supported opt-out (it replaces the older
      # `nix.enable = false`), and it is why `nix.*` options are unavailable on
      # this host — Determinate manages /etc/nix/nix.conf instead.
      determinateNix.enable = true;

      # Required for options that previously applied to whoever ran darwin-rebuild.
      system.primaryUser = username;

      users.users.${username} = {
        name = username;
        home = "/Users/${username}";
      };

      # nix-darwin's /etc/zshrc otherwise runs a full compinit, then bashcompinit,
      # then `promptinit && prompt suse` -- measured ~0.4s standalone, and the prompt
      # theme is discarded by powerlevel10k moments later. oh-my-zsh already runs
      # compinit (with -i, and its own dump) after $fpath is final, and init.zsh runs
      # bashcompinit itself for terraform, so nothing here is load-bearing.
      #
      # `enable` MUST stay true: it installs /etc/zshenv, which is what puts
      # /etc/profiles/per-user/$USER/bin on PATH.
      programs.zsh = {
        enable = true;
        enableCompletion = false;
        enableBashCompletion = false;
        promptInit = "";
      };

      # macOS settings, as they were set by hand on this Mac. A new Mac gets them
      # on its first switch; change them here rather than in System Settings.
      system.defaults = {
        dock = {
          autohide = true;
          tilesize = 78;
          show-recents = false;
          mineffect = "scale";
          minimize-to-application = false;
          wvous-br-corner = 1; # no action (was Quick Note)
        };
        NSGlobalDomain = {
          AppleInterfaceStyle = "Dark";
          KeyRepeat = 2;
          InitialKeyRepeat = 15;
          ApplePressAndHoldEnabled = false;
          AppleShowAllExtensions = true;
          AppleShowScrollBars = "Always";
          NSAutomaticSpellingCorrectionEnabled = false;
          NSAutomaticInlinePredictionEnabled = false;
          "com.apple.swipescrolldirection" = false;
        };
        finder = {
          AppleShowAllFiles = true;
          ShowStatusBar = true;
          FXPreferredViewStyle = "Nlsv";
          NewWindowTarget = "Recents";
          ShowExternalHardDrivesOnDesktop = true;
        };
        trackpad = {
          Clicking = true;
          TrackpadRightClick = true;
          TrackpadThreeFingerDrag = false;
        };
        screencapture.location = "~/Documents";
        WindowManager.GloballyEnabled = false; # Stage Manager
      };

      # Set once at install, then left alone — same contract as NixOS stateVersion.
      system.stateVersion = 7;
    };

  flake.modules.homeManager.richie-mpb =
    { config, lib, ... }:
    {
      imports = [
        hm.base
        hm.catppuccin
        hm.ghostty
        hm.zed
        hm.vscode
      ];

      home.sessionVariables.NH_FLAKE = "$HOME/nixos-config";

      # MacTeX. nix-darwin's /etc/zprofile skips path_helper, so /etc/paths.d/TeX
      # never reaches PATH and VS Code's LaTeX Workshop can't spawn pdflatex.
      home.sessionPath = [ "/Library/TeX/texbin" ];

      # Home Manager owns ~/.zprofile now; these were in the hand-written one.
      programs.zsh.profileExtra = ''
        eval "$(/opt/homebrew/bin/brew shellenv)"
        source ~/.orbstack/shell/init.zsh 2>/dev/null || :
      '';

      nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 14d";
      };

      # Linked, not copied: OmniWM reloads these on save, so edits apply without a switch.
      xdg.configFile = lib.genAttrs [ "omniwm/settings.luau" "omniwm/init.luau" ] (f: {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/dotfiles/${f}";
      });
    };
}
