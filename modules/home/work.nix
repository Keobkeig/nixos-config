# Anduril work identity and tooling. No host imports it today; a work machine
# adds `work` to its Home Manager imports.
{
  flake.modules.homeManager.work =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      home.packages = [ pkgs.amazon-ecr-credential-helper ];

      programs.git.settings = {
        user = {
          email = lib.mkForce "rxue@anduril.com";
          # SSH commit signing (GitHub Signing Key on GHE).
          signingkey = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
        };
        # Rewrite https GHE URLs to ssh so go-mod / cargo / etc. work.
        "url \"git@ghe.anduril.dev:\"".insteadOf = "https://ghe.anduril.dev";
        gpg.format = "ssh";
        commit.gpgsign = true;
        tag.gpgsign = true;
      };
    };
}
