{ inputs, ... }:

{
  flake.modules.homeManager.rex =
    {
      osConfig,
      ...
    }:

    # Rex server on the Linux machines. A personal server (systemd user service)
    # that joins the tailnet itself as rex-<hostname>, so the Mac, phone and PC
    # reach it without sshd or a Tailscale install. The Mac runs Rex.app instead.
    #
    # First start only: sign the node in with the link from `rex server status`.
    # Lingering (users.users.<name>.linger in the host config) keeps it running
    # while logged out.
    {
      imports = [ inputs.rex.homeManagerModules.default ];

      services.rex = {
        enable = true;
        tailscale = {
          enable = true;
          hostname = "rex-${osConfig.networking.hostName}";
        };
      };

      # The guard needs programs.ssh to own ~/.ssh/config, which these machines
      # don't do. Run `rex terminfo setup` once instead if ssh from a Rex terminal
      # there trips over TERM=xterm-rex.
      programs.rex.sshGuard = false;
    };
}
