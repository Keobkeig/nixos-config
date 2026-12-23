{
  # The agent itself is DankMaterialShell's (its README: it "replaces ...
  # polkit"); a second agent such as polkit-gnome would race it to register.
  flake.modules.nixos.polkit.security.polkit.enable = true;
}
