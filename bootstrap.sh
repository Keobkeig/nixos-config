#!/usr/bin/env bash
# Set up a new Mac or Linux machine (WSL included) from this repo:
#
#   curl -fsSL https://raw.githubusercontent.com/Keobkeig/nixos-config/master/bootstrap.sh | bash
#
# Installs Nix, clones ~/nixos-config, applies this machine's config, then asks
# about Tailscale and TailRemote. Safe to re-run: done steps are skipped.
set -euo pipefail

repo_url=https://github.com/Keobkeig/nixos-config
dir="$HOME/nixos-config"
os=$(uname -s)
wsl=false
grep -qi microsoft /proc/version 2>/dev/null && wsl=true
nixos=false
[ -e /etc/NIXOS ] && nixos=true

ask() {
  local a
  read -rp "$1 [y/N] " a </dev/tty
  [[ $a == [yY]* ]]
}

# Fetch a TailRemote release asset and check it against its .sha256.
tailremote_fetch() {
  local name=$1 out=$2 base=https://github.com/LewisOrton/tailremote/releases/latest/download
  curl -fsSL "$base/$name" -o "$out"
  echo "$(curl -fsSL "$base/$name.sha256" | cut -d' ' -f1)  $out" | shasum -a 256 -c -
}

echo "== Nix"
if [ ! -e /nix/var/nix/profiles/default/bin/nix ] && ! $nixos; then
  curl -fsSL https://install.determinate.systems/nix | sh -s -- install --no-confirm
fi
# shellcheck source=/dev/null
[ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ] &&
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

echo "== ~/nixos-config"
[ -d "$dir/.git" ] || nix shell nixpkgs#git -c git clone "$repo_url" "$dir"

echo "== Apply this machine's config"
has() { [ "$(nix eval --impure --expr "(builtins.getFlake \"$dir\").$1 ? \"$2\"")" = true ]; }
missing() {
  echo "No $1 \"$2\" in the flake. Add modules/hosts/$2.nix (copy the nearest host), push, re-run." >&2
  exit 1
}
if [ "$os" = Darwin ]; then
  host=$(scutil --get LocalHostName)
  has darwinConfigurations "$host" || missing darwinConfigurations "$host"
  sudo nix run nix-darwin -- switch --flake "$dir#$host"
elif $nixos; then
  host=$(hostname)
  has nixosConfigurations "$host" || missing nixosConfigurations "$host"
  sudo nixos-rebuild switch --flake "$dir#$host"
else
  has homeConfigurations "$USER" || missing homeConfigurations "$USER"
  hm=$(nix build --no-link --print-out-paths "$dir#homeConfigurations.$USER.activationPackage")
  HOME_MANAGER_BACKUP_EXT=bak "$hm/activate"
  # Nix's zsh as the login shell.
  zsh="$HOME/.local/state/nix/profiles/home-manager/home-path/bin/zsh"
  grep -qx "$zsh" /etc/shells || echo "$zsh" | sudo tee -a /etc/shells >/dev/null
  [ "$(getent passwd "$USER" | cut -d: -f7)" = "$zsh" ] || sudo chsh -s "$zsh" "$USER"
fi

echo "== Tailscale"
if $wsl; then
  echo "WSL reaches the tailnet through Windows; windows/Install-WindowsSetup.ps1 asks about it."
elif [ -d /Applications/Tailscale.app ] || command -v tailscale >/dev/null; then
  echo "Already installed."
elif ask "Join this machine to your tailnet with Tailscale?"; then
  if [ "$os" = Darwin ]; then
    # The standalone app: updates itself, and its CLI comes with it.
    curl -fsSL https://pkgs.tailscale.com/stable/Tailscale-latest-macos.pkg -o /tmp/tailscale.pkg
    sudo installer -pkg /tmp/tailscale.pkg -target /
    open -a Tailscale && echo "Sign in from the menu bar icon."
  elif $nixos; then
    echo "Add nixos.tailscale to this host in modules/hosts, switch, then: sudo tailscale up --ssh"
  else
    curl -fsSL https://tailscale.com/install.sh | sh
    sudo tailscale up --ssh
  fi
fi

echo "== TailRemote (see and control this screen from your other devices)"
if $wsl || $nixos; then
  echo "Skipped here (the Windows host covers the PC; on NixOS install the .deb's contents by hand)."
elif [ -d /Applications/TailRemote.app ] || command -v tailremote-host >/dev/null; then
  echo "Already installed."
elif ask "Install the TailRemote host?"; then
  if [ "$os" = Darwin ]; then
    tailremote_fetch TailRemote-arm64.zip /tmp/TailRemote.zip
    ditto -x -k /tmp/TailRemote.zip /Applications
    open -a TailRemote
    echo "Grant Screen Recording and Accessibility when asked, then open https://<this-machine>.<tailnet>.ts.net:7443"
  else
    tailremote_fetch "tailremote-$(dpkg --print-architecture).deb" /tmp/tailremote.deb
    sudo apt-get install -y /tmp/tailremote.deb
    systemctl --user enable --now tailremote-host.service
  fi
fi

echo "Done."
