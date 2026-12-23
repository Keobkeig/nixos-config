{
  flake.modules.nixos.polkit =
    { config, pkgs, ... }:

    {
      # Polkit authentication agent
      security.polkit.enable = true;

      # Polkit agent for niri (runs as user service)
      systemd.user.services.polkit-gnome-authentication-agent-1 = {
        description = "polkit-gnome-authentication-agent-1";
        wantedBy = [ "graphical-session.target" ];
        wants = [ "graphical-session.target" ];
        after = [ "graphical-session.target" ];
        serviceConfig = {
          Type = "simple";
          ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
          Restart = "on-failure";
          RestartSec = 1;
          TimeoutStopSec = 10;
        };
      };

      environment.systemPackages = [ pkgs.polkit_gnome ];
    };
}
