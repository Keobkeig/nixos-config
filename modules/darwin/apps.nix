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
        "android-file-transfer"
        "android-platform-tools"
        "android-studio"
        "arduino-ide"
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
        "iterm2"
        "libreoffice"
        "locationsimulator"
        "mactex-no-gui"
        "obsidian"
        "opencode-desktop"
        "openmtp"
        "openscreen"
        "orbstack"
        "paintbrush"
        "pgadmin4"
        "playcover-community"
        "prismlauncher"
        "processing"
        "raycast"
        "rectangle"
        "rex-app"
        "roblox"
        "robloxstudio"
        "scenebuilder"
        "screen-studio"
        "session-manager-plugin"
        "slack-cli"
        "spline"
        "spotify"
        "steam"
        "surgedm/tap/surge"
        "tradingview"
        "trae"
        "visual-studio-code"
        "visualvm"
        "vitalsource-bookshelf"
        "wine-stable"
        "wispr-flow"
        "zed"
        "zen"
      ];
    };
  };
}
