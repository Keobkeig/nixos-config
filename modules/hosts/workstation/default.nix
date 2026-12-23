{ config, inputs, ... }:

let
  inherit (config) username;
  nixos = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
in
{
  # No `system` and no `pkgs` passed to nixosSystem on purpose: both are set
  # through the module system below (nixpkgs.hostPlatform, nixpkgs.config,
  # nixpkgs.overlays). A pre-built pkgs would silently disable those options.
  flake.nixosConfigurations.workstation = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      # Generated per-machine on first install: `nixos-generate-config --root /mnt`.
      ./_hardware-configuration.nix

      nixos.boot
      nixos.nvidia
      nixos.audio
      nixos.bluetooth

      nixos.niri
      nixos.dms
      nixos.xdg

      nixos.security-tools
      nixos.security-tools-gui
      nixos.gui

      nixos.networking
      nixos.docker
      nixos.polkit
      nixos.keyring

      nixos.stylix

      nixos.workstation

      inputs.home-manager.nixosModules.home-manager
      {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.users.${username}.imports = [
          hm.base
          hm.spicetify
          hm.dms
          hm.ghostty
          hm.rex
          hm.zathura
          hm.gaming
          hm.stylix
          hm.niri
          hm.zed
          { home.sessionVariables.NH_FLAKE = "$HOME/nixos-config"; }
        ];
      }
    ];
  };

  flake.checks.x86_64-linux.workstation =
    config.flake.nixosConfigurations.workstation.config.system.build.toplevel;

  flake.modules.nixos.workstation =
    { pkgs, ... }:

    {
      # Package set. These used to be baked into a pre-built `linuxPkgs` handed in
      # through specialArgs, which silently disabled the nixpkgs.* options -- an
      # overlay added in any module would have been discarded with no error. Built
      # through the module system instead, so these actually take effect.
      nixpkgs = {
        hostPlatform = "x86_64-linux";
        config = {
          allowUnfree = true;
          nvidia.acceptLicense = true;
        };
        overlays = [
          # Provides cachyosKernels, used by nixos.boot
          inputs.nix-cachyos-kernel.overlays.default
        ];
      };

      # Hostname
      networking.hostName = "workstation";

      # Timezone and locale
      time.timeZone = "America/New_York";
      i18n.defaultLocale = "en_US.UTF-8";
      i18n.extraLocaleSettings = {
        LC_ADDRESS = "en_US.UTF-8";
        LC_IDENTIFICATION = "en_US.UTF-8";
        LC_MEASUREMENT = "en_US.UTF-8";
        LC_MONETARY = "en_US.UTF-8";
        LC_NAME = "en_US.UTF-8";
        LC_NUMERIC = "en_US.UTF-8";
        LC_PAPER = "en_US.UTF-8";
        LC_TELEPHONE = "en_US.UTF-8";
        LC_TIME = "en_US.UTF-8";
      };

      # User account
      users.users.${username} = {
        isNormalUser = true;
        # Keep the Rex user service (modules/home/rex.nix) running while logged out.
        linger = true;
        description = username;
        extraGroups = [
          "networkmanager"
          "wheel"
          "docker"
          "audio"
          "video"
        ];
        shell = pkgs.zsh;
      };

      # Enable zsh system-wide (matches users.users.<user>.shell; HM owns the config)
      programs.zsh.enable = true;

      # SSD trim, swap-in-RAM, /tmp cleanup, firmware updates
      services.fstrim.enable = true;
      zramSwap.enable = true;
      boot.tmp.cleanOnBoot = true;
      services.fwupd.enable = true;

      # Nix settings
      nix = {
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          auto-optimise-store = true;
          substituters = [
            "https://cache.nixos.org"
            "https://xddxdd.cachix.org"
          ];
          trusted-public-keys = [
            "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
            "xddxdd.cachix.org-1:ay1HJyNDYmlSwj5NXQG065C8LfoqqKaTNCyzeixGjf8="
          ];
        };

        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 14d";
        };
      };

      # System state version
      system.stateVersion = "24.11";
    };
}
