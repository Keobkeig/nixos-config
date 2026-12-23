# Joins the tailnet as a machine (the Mac and Windows run Tailscale's own apps).
# First boot only: `sudo tailscale up`, then sign in with the printed link.
{
  flake.modules.nixos.tailscale = {
    services.tailscale = {
      enable = true;
      openFirewall = true;
      # Tailscale SSH: `ssh workstation` from any tailnet device, no keys to copy.
      extraUpFlags = [ "--ssh" ];
    };
    networking.firewall.trustedInterfaces = [ "tailscale0" ];
  };
}
