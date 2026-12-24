# The Mac's GUI apps, as Homebrew casks (the official signed builds; most update
# themselves). A new Mac installs them all on its first switch.
#
# Activation only installs what's missing: no upgrades (several casks need sudo
# to upgrade, which the unattended daily switch can't answer) and no cleanup
# (anything installed by hand is left alone). To add an app: put its cask here,
# or `brew install --cask --adopt NAME` for one already in /Applications.
# Not listed: gcloud-cli (Nix's google-cloud-sdk covers new machines).
{
  flake.modules.darwin.apps = {
    homebrew = {
      enable = true;
      onActivation = {
        autoUpdate = false;
        upgrade = false;
        cleanup = "none";
      };
      taps = [
        "nikitabobko/tap"
        "surgedm/tap"
      ];
      casks = [
        "nikitabobko/tap/aerospace"
        "android-platform-tools"
        "android-studio"
        "arduino-ide"
        "beekeeper-studio"
        "beeper"
        "blender"
        "brave-browser"
        "cap"
        "chatgpt"
        "claude"
        "discord"
        "font-jetbrains-mono-nerd-font"
        "ghostty"
        "google-chrome"
        "gstreamer-runtime"
        "libreoffice"
        "locationsimulator"
        "mactex-no-gui"
        "obsidian"
        "opencode-desktop"
        "openmtp"
        "orbstack"
        "pgadmin4"
        "playcover-community"
        "prismlauncher"
        "processing"
        "raycast"
        "rex-app"
        "roblox"
        "robloxstudio"
        "scenebuilder"
        "session-manager-plugin"
        "slack-cli"
        "spotify"
        "steam"
        "surgedm/tap/surge"
        "utm"
        "visual-studio-code"
        "visualvm"
        "vitalsource-bookshelf"
        "voiceink"
        "wine-stable"
        "wispr-flow"
        "zed"
        "zen"
      ];
    };
  };
}
