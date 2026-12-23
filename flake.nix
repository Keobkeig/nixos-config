{
  description = "NixOS, nix-darwin and Home Manager configuration (dendritic)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Dendritic layout: every file under modules/ is a flake-parts module,
    # loaded by import-tree (paths with a `_` component are skipped).
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    import-tree.url = "github:vic/import-tree";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-cachyos-kernel = {
      url = "github:xddxdd/nix-cachyos-kernel";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dms = {
      url = "github:AvengeMedia/DankMaterialShell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin-bat = {
      url = "github:catppuccin/bat/6810349b28055dce54076712fc05fc68da4b8ec0";
      flake = false;
    };

    catppuccin-btop = {
      url = "github:catppuccin/btop/f437574b600f1c6d932627050b15ff5153b58fa3";
      flake = false;
    };

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/2605.7.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      # Linux theming engine: one scheme drives GTK, Qt, cursors, fonts and apps.
      # Pinned to the release matching our nixpkgs, same discipline as nix-darwin;
      # bump both in lockstep.
      url = "github:nix-community/stylix/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      # nix-darwin enforces that its release matches nixpkgs'. Our nixpkgs pin is
      # currently 26.05, so this tracks the matching nix-darwin-26.05 branch.
      # IMPORTANT: bump this branch in lockstep whenever nixpkgs moves to a new
      # release (master pairs with nixpkgs-unstable), or eval will fail loudly.
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Determinate's own module, so nix-darwin can opt out of managing Nix.
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";

    # herdr — agent-aware terminal multiplexer (not in our pinned nixpkgs yet).
    # Pinned by tag; bump the tag to update. Deliberately does NOT follow our
    # nixpkgs: herdr pins a newer nixpkgs + rust-overlay to build against.
    herdr = {
      url = "github:herdrdev/herdr/v0.8.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Rex — terminal multiplexer server for the Linux machines (prebuilt binary
    # flake, stable channel). flake.lock pins the release; `nix flake update rex`
    # moves to the newest one.
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
