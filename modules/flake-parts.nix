# Flake-wide wiring. Every other file under modules/ adds features to
# flake.modules.<class>.<aspect> (class = nixos | darwin | homeManager), and the
# files under hosts/ assemble those aspects into configurations.
#
# Checks:
#
#   nix flake check                 # this system only
#   nix flake check --all-systems   # every host
#
# The x86_64-linux host checks cannot be *built* on macOS, but --all-systems
# still evaluates them, which is what catches option typos, renamed attributes
# and conflicting definitions in the shared Home Manager aspects.
{ inputs, lib, ... }:

{
  imports = [
    inputs.flake-parts.flakeModules.modules
    inputs.treefmt-nix.flakeModule
  ];

  # The account name on every machine except the PC's Ubuntu WSL.
  options.username = lib.mkOption {
    type = lib.types.str;
    default = "rxue";
  };

  # `nix fmt`, plus the `treefmt` check.
  #
  # Scoped to Nix only on purpose: pulling in stylua/prettier would reformat
  # dotfiles/nvim and friends wholesale, which is churn without benefit here.
  config = {
    systems = [
      "aarch64-darwin"
      "x86_64-linux"
    ];

    perSystem.treefmt = {
      projectRootFile = "flake.nix";
      programs.nixfmt.enable = true;
    };
  };
}
