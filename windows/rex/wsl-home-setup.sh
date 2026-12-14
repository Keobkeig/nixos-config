#!/usr/bin/env bash
# One-time setup of the PC's Ubuntu WSL: nix, nixos-config, Home Manager, zsh.
set -euo pipefail

echo "== 1/4 Nix (Determinate installer; sudo asks for your Ubuntu password)"
if [ ! -e /nix/var/nix/profiles/default/bin/nix ]; then
  curl -fsSL https://install.determinate.systems/nix | sh -s -- install --no-confirm
fi
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

echo "== 2/4 nixos-config"
command -v git >/dev/null || sudo apt-get install -y git
[ -d ~/nixos-config/.git ] || git clone https://github.com/Keobkeig/nixos-config ~/nixos-config
git -C ~/nixos-config pull --ff-only

echo "== 3/4 Home Manager (existing dotfiles are kept as *.bak)"
hm=$(nix build --no-link --print-out-paths ~/nixos-config#homeConfigurations.keobkeig.activationPackage)
HOME_MANAGER_BACKUP_EXT=bak "$hm/activate"

echo "== 4/4 zsh as your login shell"
zsh="$HOME/.nix-profile/bin/zsh"
[ -x "$zsh" ] || zsh="$HOME/.local/state/nix/profiles/home-manager/home-path/bin/zsh"
grep -qx "$zsh" /etc/shells || echo "$zsh" | sudo tee -a /etc/shells >/dev/null
sudo chsh -s "$zsh" "$USER"

echo "Done: zsh is $zsh. Open a new pane on the PC to get it."
