{
  flake.modules.nixos.keyring =
    { config, pkgs, ... }:

    {
      # GNOME Keyring
      services.gnome.gnome-keyring.enable = true;

      # Its SSH agent is gcr-ssh-agent, which sets SSH_AUTH_SOCK itself.

      # PAM integration
      security.pam.services.login.enableGnomeKeyring = true;

      # Seahorse for GUI management
      environment.systemPackages = with pkgs; [
        gnome-keyring
        seahorse
        libsecret
      ];
    };
}
