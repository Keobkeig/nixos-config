# Home Manager on every machine. Other files add to this same aspect
# (git, zsh, herdr, ...), so a host gets all of it by importing `base`.
{ config, inputs, ... }:

let
  inherit (config) palette;
in
{
  flake.modules.homeManager.base =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      imports = [ inputs.nix-index-database.homeModules.nix-index ];

      # Directories the tmux and herdr sessionizers search. Missing paths are
      # silently ignored (find ... 2>/dev/null). A host's setting replaces this list.
      options.sessionizer.paths = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          "~/Documents/Work"
          "~/Documents/Programming"
          "/Users/Programming"
          "~/Documents/Textbooks"
        ];
      };

      config = {
        home.stateVersion = "24.11";

        home.packages =
          (with pkgs; [
            gh
            docker-compose
            lazydocker

            eza
            tree
            ripgrep
            fd
            jq
            yq
            htop

            wget
            curl
            httpie

            neovim
            gcc
            cmake
            gnumake
            pkg-config

            unzip
            zip
            p7zip

            awscli2
            google-cloud-sdk

            yazi
            nh
            file
            watch

            python3
            python3Packages.pip
            uv
            rustup
            nodejs
            bun
            go
            jdk
            opam
            ocaml
            lua
            luarocks
            zig

            typescript-language-server
            vscode-langservers-extracted
            lua-language-server
            nil
            nixfmt
            pyright
            ruff
            gopls
          ])
          ++ (with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
            opencode
            gemini-cli
          ])
          ++ [
            # rustup exposes a rust-analyzer proxy. Prefer the standalone LSP while
            # retaining rustup as the Rust toolchain owner.
            (pkgs.lib.hiPrio pkgs.rust-analyzer)
          ]
          ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux (
            with pkgs;
            [
              unrar
              which
              pciutils
              usbutils
              lsof
            ]
          )
          ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin (
            with pkgs;
            [
              coreutils
              findutils
              gnugrep
              gnused
            ]
          );

        # Rex's config, linked (not copied) so edits in Rex save to the repo. The
        # Windows side copies the same files to %AppData%\rex.
        xdg.configFile = lib.genAttrs [ "rex/init.lua" "rex/Catppuccin Macchiato Black" ] (f: {
          source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/dotfiles/${f}";
        });

        programs.bat.enable = true;

        programs.nix-index-database.comma.enable = true;

        home.sessionVariables = {
          GOPATH = "$HOME/go";
          CARGO_HOME = "$HOME/.cargo";
          RUSTUP_HOME = "$HOME/.rustup";
          EDITOR = "nvim";
          _ZO_DOCTOR = "0";
        };

        programs.home-manager.enable = true;

        programs.readline = {
          enable = true;
          extraConfig = ''
            $include /etc/inputrc
            "\e[A":history-search-backward
            "\e[B":history-search-forward
          '';
        };

        programs.btop = {
          enable = true;
          settings = {
            theme_background = false;
            vim_keys = true;
          };
        };

        programs.fastfetch.enable = true;

        programs.tmux = {
          enable = true;
          shell = "${pkgs.zsh}/bin/zsh";
          terminal = "tmux-256color";
          prefix = "C-a";
          baseIndex = 1;
          escapeTime = 0;
          historyLimit = 10000;
          mouse = true;
          keyMode = "vi";

          extraConfig = ''
            set -g default-command "${pkgs.zsh}/bin/zsh"
            source-file ${config.home.homeDirectory}/nixos-config/dotfiles/tmux/tmux.local.conf
          '';

          plugins = with pkgs.tmuxPlugins; [
            sensible
            vim-tmux-navigator
            {
              plugin = resurrect;
              extraConfig = "set -g @resurrect-strategy-nvim 'session'";
            }
            {
              plugin = continuum;
              extraConfig = ''
                set -g @continuum-restore 'on'
                set -g @continuum-save-interval '10'
              '';
            }
          ];
        };

        home.file.".local/scripts/tmux-sessionizer" = {
          executable = true;
          text = ''
            #!/usr/bin/env bash

            if [[ $# -eq 1 ]]; then
                selected=$1
            else
                selected=$(find ${lib.concatStringsSep " " config.sessionizer.paths} -mindepth 1 -maxdepth 1 -type d 2>/dev/null | fzf)
            fi

            if [[ -z $selected ]]; then
                exit 0
            fi

            selected_name=$(basename "$selected" | tr '. ' '_')
            tmux_running=$(pgrep tmux)

            printf '\e]1;%s\a' "$selected_name"

            if [[ -z $TMUX ]] && [[ -z $tmux_running ]]; then
                tmux new-session -s "$selected_name" -c "$selected"
                exit 0
            fi

            if ! tmux has-session -t="$selected_name" 2> /dev/null; then
                tmux new-session -ds "$selected_name" -c "$selected"
            fi

            if [[ -z $TMUX ]]; then
                tmux attach -t "$selected_name"
            else
                tmux switch-client -t "$selected_name"
            fi
          '';
        };

        programs.fzf = {
          enable = true;
          enableFishIntegration = false;
          enableZshIntegration = true;
          defaultCommand = "fd --type f --hidden --follow --exclude .git";
          defaultOptions = [
            "--height 40%"
            "--layout=reverse"
            "--border"
            "--color=bg+:${palette.surface0},bg:${palette.base},spinner:${palette.rosewater},hl:${palette.red}"
            "--color=fg:${palette.text},header:${palette.red},info:${palette.mauve},pointer:${palette.rosewater}"
            "--color=marker:${palette.rosewater},fg+:${palette.text},prompt:${palette.mauve},hl+:${palette.red}"
          ];
          fileWidget.command = "fd --type f --hidden --follow --exclude .git";
          changeDirWidget.command = "fd --type d --hidden --follow --exclude .git";
        };

        programs.direnv = {
          enable = true;
          nix-direnv.enable = true;
        };

        programs.zoxide = {
          enable = true;
          enableFishIntegration = false;
          enableZshIntegration = false;
          options = [
            "--cmd"
            "cd"
          ];
        };
      };
    };
}
