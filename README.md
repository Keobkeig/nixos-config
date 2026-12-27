# Cross-Platform System Configuration

A reproducible macOS, Ubuntu WSL and native Windows configuration built around one
shared Home Manager profile: Zsh + Powerlevel10k, tmux, Neovim, Catppuccin
Macchiato throughout. NixOS modules for a future Linux PC are kept, unused.

## Layout (dendritic)

Every `.nix` file under `modules/` is a [flake-parts](https://flake.parts) module,
loaded automatically by [import-tree](https://github.com/vic/import-tree) (paths
containing a `_` component are skipped). A file adds one feature, for every
class it touches, to `flake.modules.<class>.<aspect>`:

- `modules/home/` — Home Manager aspects. Files that add to `homeManager.base`
  (core packages, git, zsh, neovim, tmux, claude) apply on every machine.
- `modules/{hardware,services,desktop,packages,theme}/` — NixOS aspects, not used
  by any host today. `niri`, `dms` and `stylix` each define a NixOS and a Home
  Manager half.
- `modules/hosts/` — one file per machine: picks aspects and defines the flake
  output and its check. Host-only settings live there too.

| Host | Flake output | Aspects beyond `base` |
| --- | --- | --- |
| macOS | `darwinConfigurations.richie-mpb` | catppuccin, ghostty, zed; Aerospace, MacTeX path |
| Ubuntu WSL (PC) | `homeConfigurations.keobkeig` | catppuccin; Windows rex wrapper |
| Native Windows | `windows\Install-WindowsSetup.ps1` | YASB, GlazeWM, AutoHotkey (PowerShell, not Nix) |

Shared values are flake-level options, not `specialArgs`: `config.username` and
`config.palette` in any flake-parts module; `sessionizer.paths` inside Home
Manager.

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

## A Linux PC later

There's no NixOS host right now; the pieces are still here. To bring one back, add
`modules/hosts/<name>/default.nix` with a `flake.nixosConfigurations.<name>` that
imports its `_hardware-configuration.nix` (from `nixos-generate-config`) and the
aspects it wants: `nixos.{base,boot,nvidia,audio,bluetooth,niri,dms,xdg,gui,
networking,docker,polkit,keyring,stylix,tailscale,security-tools,security-tools-gui}`, plus Home
Manager's `hm.{spicetify,dms,niri,stylix,gaming,zathura,ghostty,zed,rex}`. Add it
to the eval step in `.github/workflows/update.yml`. The last full host config,
LUKS/btrfs install steps included, is in git history before this README changed.

## Adding Packages

- **Shared Unix CLI tools, languages, shell behavior**: `modules/home/base.nix`
- **One machine only**: its file in `modules/hosts/`
- **Mac GUI apps (Homebrew casks)**: `modules/darwin/apps.nix`
- **A new feature**: a new file in `modules/` defining `flake.modules.<class>.<name>`,
  then add `<name>` to the hosts that want it

Then `hms` (nh switch for whichever machine you are on).

## Rebuild the Windows Shell

The portable Windows configuration under [`windows/`](windows/README.md)
recreates the YASB bar, Catppuccin Macchiato styling, GlazeWM workspaces and
keybindings, AutoHotkey tiling toggle, wallpaper gallery, and Microsoft web-app
shortcuts.

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\windows\Install-WindowsSetup.ps1 -InstallPackages -ImportWindotsWallpapers
```

## Editing Neovim Config

`~/.config/nvim` is symlinked to `dotfiles/nvim/`, so edits apply without a rebuild.
