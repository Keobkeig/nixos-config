# Cross-Platform System Configuration

A reproducible macOS, NixOS, NixOS-WSL, and native Windows configuration built
around one shared Unix Home Manager profile.

## Features

- **Window Manager**: niri (Wayland scrolling compositor)
- **Desktop Shell**: DankMaterialShell (replaces waybar, mako, fuzzel, swaylock, swayidle)
- **Kernel**: CachyOS patches for performance
- **Theme**: Catppuccin Macchiato throughout
- **Shell**: Zsh + Powerlevel10k + Tmux
- **Editor**: Neovim (symlinked config for mutability)

## Layout (dendritic)

Every `.nix` file under `modules/` is a [flake-parts](https://flake.parts) module,
loaded automatically by [import-tree](https://github.com/vic/import-tree) (paths
containing a `_` component are skipped). A file adds one feature, for every
class it touches, to `flake.modules.<class>.<aspect>`:

- `modules/home/` — Home Manager aspects. Files that add to `homeManager.base`
  (core packages, git, zsh, neovim, tmux, herdr, claude) apply on every machine.
- `modules/{hardware,services,desktop,packages,theme}/` — NixOS aspects.
  `niri`, `dms` and `stylix` each define a NixOS and a Home Manager half.
- `modules/hosts/` — one file per machine: picks aspects and defines the flake
  output and its check. Host-only settings live there too.

| Host | Flake output | Aspects beyond `base` |
| --- | --- | --- |
| macOS | `darwinConfigurations.richie-mpb` | catppuccin, ghostty, zed; Aerospace, MacTeX path |
| NixOS desktop | `nixosConfigurations.workstation` | hardware, niri, dms, stylix, GUI apps, gaming, services, rex |
| NixOS-WSL | `nixosConfigurations.wsl` | catppuccin, rex, security-tools |
| Ubuntu WSL (PC) | `homeConfigurations.keobkeig` | catppuccin; Windows rex wrapper |
| Native Windows | `windows\Install-WindowsSetup.ps1` | YASB, GlazeWM, AutoHotkey (PowerShell, not Nix) |

Shared values are flake-level options, not `specialArgs`: `config.username` and
`config.palette` in any flake-parts module; `sessionizer.paths` inside Home
Manager. A work machine adds the `work` Home Manager aspect.

## New machine

On a Mac, Linux box or WSL distro:

```bash
curl -fsSL https://raw.githubusercontent.com/Keobkeig/nixos-config/master/bootstrap.sh | bash
```

It installs Nix, clones this repo, applies the machine's host config (add one under
`modules/hosts/` first if it's new), and asks whether to set up Tailscale and the
TailRemote host. On Windows, `windows/Install-WindowsSetup.ps1` asks the same.

## Updates

Nothing to do by hand. A daily GitHub Action (`.github/workflows/update.yml`)
updates `flake.lock` and pushes it to master only if every host evaluates and the
Mac builds. Each machine then pulls master and switches daily
(`modules/auto-upgrade.nix`; Mac log: `/var/log/nixos-config-upgrade.log`). A
machine whose `~/nixos-config` is on another branch, or can't fast-forward, is
left alone. AI CLIs come from `llm-agents.nix`, which is updated daily.

## Fresh Install

### 1. Partition the Disk

Boot NixOS minimal ISO and partition:

```bash
# Create partitions
gdisk /dev/nvme0n1
# p1: 512MB EFI (type EF00)
# p2: rest for LUKS (type 8309)

# Format EFI
mkfs.fat -F 32 /dev/nvme0n1p1

# Setup LUKS
cryptsetup luksFormat /dev/nvme0n1p2
cryptsetup open /dev/nvme0n1p2 cryptroot
```

### 2. Create Btrfs Subvolumes

```bash
mkfs.btrfs /dev/mapper/cryptroot

mount /dev/mapper/cryptroot /mnt
btrfs subvolume create /mnt/@
btrfs subvolume create /mnt/@home
btrfs subvolume create /mnt/@nix
btrfs subvolume create /mnt/@log
umount /mnt
```

### 3. Mount Everything

```bash
mount -o subvol=@,compress=zstd,noatime /dev/mapper/cryptroot /mnt
mkdir -p /mnt/{home,nix,var/log,boot}
mount -o subvol=@home,compress=zstd,noatime /dev/mapper/cryptroot /mnt/home
mount -o subvol=@nix,compress=zstd,noatime /dev/mapper/cryptroot /mnt/nix
mount -o subvol=@log,compress=zstd,noatime /dev/mapper/cryptroot /mnt/var/log
mount /dev/nvme0n1p1 /mnt/boot
```

### 4. Generate Hardware Config

```bash
nixos-generate-config --root /mnt
# Copy /mnt/etc/nixos/hardware-configuration.nix to repo
```

### 5. Clone and Install

```bash
mkdir -p /mnt/home/rxue
git clone <repo-url> /mnt/home/rxue/nixos-config
cd /mnt/home/rxue/nixos-config

# Update hardware-configuration.nix with generated one
# Update boot.nix LUKS UUID
# Update modules/hosts/workstation/_hardware-configuration.nix UUIDs

nixos-install --flake .#workstation
```

### 6. Post-Install

```bash
# After reboot and login
rustup default stable
opam init
```

## Day-to-Day Usage

### Rebuild System

```bash
# Full rebuild
sudo nixos-rebuild switch --flake ~/nixos-config#workstation

# Test without making permanent
sudo nixos-rebuild test --flake ~/nixos-config#workstation

# Build only (check for errors)
sudo nixos-rebuild build --flake ~/nixos-config#workstation
```

### Rebuild NixOS-WSL

```bash
# From Windows
wsl -d NixOS

# From NixOS-WSL
sudo nixos-rebuild switch --flake path:$HOME/nixos-config#wsl
```

The WSL host reuses the shell, terminal tools, language toolchains, Git, tmux,
Herdr, Neovim, and Catppuccin configuration. It intentionally excludes the
bootloader, kernel, GPU, display-manager, Wayland, audio, Bluetooth, gaming,
and desktop application modules used by the physical workstation.

### Rebuild the Windows Shell

The portable Windows configuration under [`windows/`](windows/README.md)
recreates the YASB bar, Catppuccin Macchiato styling, GlazeWM workspaces and
keybindings, AutoHotkey tiling toggle, wallpaper gallery, and Microsoft web-app
shortcuts. YASB is the only bar; Zebar is intentionally excluded.

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\windows\Install-WindowsSetup.ps1 -InstallPackages -ImportWindotsWallpapers
```

GlazeWM remains off after login until `Win+Ctrl+Shift+T` is pressed. Open the
styled keyboard-help popup with `Alt+,`.

### Update Packages

```bash
# Update all inputs
cd ~/nixos-config
nix flake update
sudo nixos-rebuild switch --flake .#workstation

# Update specific input
nix flake update nixpkgs
```

### Rollback

```bash
# Rollback to previous generation
sudo nixos-rebuild switch --rollback

# Or select from boot menu
```

### Garbage Collection

```bash
# Manual cleanup
sudo nix-collect-garbage --delete-older-than 14d

# Automatic: configured weekly in modules/hosts/workstation/default.nix
```

## Adding Packages

Edit the appropriate module:

- **Shared Unix CLI tools, languages, shell behavior**: `modules/home/base.nix`
- **One machine only**: its file in `modules/hosts/`
- **A new feature**: a new file in `modules/` defining `flake.modules.<class>.<name>`,
  then add `<name>` to the hosts that want it
- **Security tools**: `modules/packages/security.nix`
- **GUI apps**: `modules/packages/gui.nix`

Then rebuild:

```bash
sudo nixos-rebuild switch --flake ~/nixos-config#workstation
```

## Editing Neovim Config

The neovim config is symlinked from `dotfiles/nvim/` for mutability. Edit directly without rebuilding:

```bash
nvim ~/nixos-config/dotfiles/nvim/lua/rxue/plugins/...
```

## Editing Niri Config

Similarly, niri config is symlinked:

```bash
nvim ~/nixos-config/dotfiles/niri/config.kdl
```

## Keybindings (Niri)

| Key | Action |
|-----|--------|
| `Mod+Return` | Terminal (Kitty) |
| `Mod+D` | App launcher (DMS) |
| `Mod+E` | File manager (Thunar) |
| `Mod+B` | Browser (Zen) |
| `Mod+Q` | Close window |
| `Mod+H/J/K/L` | Focus left/down/up/right |
| `Mod+Shift+H/J/K/L` | Move window |
| `Mod+1-9` | Switch workspace |
| `Mod+Shift+1-9` | Move to workspace |
| `Mod+F` | Maximize column |
| `Mod+Shift+F` | Fullscreen |
| `Print` | Screenshot (selection) |
| `Mod+Shift+E` | Quit niri |

## Verification Checklist

After fresh install:

1. [ ] Boot into SDDM with Catppuccin theme
2. [ ] Login → niri starts → DMS panel visible
3. [ ] Open Kitty → fish + starship prompt
4. [ ] Run `fastfetch` → CachyOS kernel
5. [ ] Run `nvidia-smi` → GPU detected
6. [ ] Open neovim → plugins load
7. [ ] `pactl list sinks` → PipeWire working
8. [ ] DMS launcher works
9. [ ] Screenshot → grim+slurp+satty
10. [ ] Steam launches
