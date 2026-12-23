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

    # DankMaterialShell's login greeter (split out of the dms repo).
    dank-greeter = {
      url = "github:duxlabs-dev/dux-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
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
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      # Linux theming engine: one scheme drives GTK, Qt, cursors, fonts and apps.
      # master pairs with nixpkgs unstable, like nix-darwin below.
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      # nix-darwin enforces that its release matches nixpkgs'. nixpkgs tracks
      # unstable, which nix-darwin master pairs with, so `nix flake update` never
      # needs a branch bump. (A release branch here froze updates at 26.05.)
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Determinate's own module, so nix-darwin can opt out of managing Nix.
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";

    # Fast-moving AI CLIs (claude-code, opencode, gemini-cli), updated daily
    # upstream, so they don't wait on nixpkgs.
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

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
