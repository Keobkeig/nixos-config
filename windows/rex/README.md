# Rex and WSL on the PC

How the PC joins the Rex setup described in `dotfiles/claude/CLAUDE.md`. Everything
Linux-side (zsh, `claude`, the WSL `rex` wrapper) is the `homeConfigurations.keobkeig`
Home Manager config; this folder holds the Windows-side pieces and one-time steps.

## 1. Rex server (PowerShell, no admin)

Install Rex Server, then start it at sign-in, listening on the tailnet:

```powershell
rex server install --user -- --extra-listen tailnet://:7297
rex hosts add mac https://richies-macbook-pro-rex.TAILNET.ts.net --icon laptop   # TAILNET: Tailscale admin → DNS
New-Item -ItemType Directory -Force "$HOME\jobs"
```

`--user` uses a Run key, so it needs no password (the boot service does, and this
account has none). The `mac` host is added here because the PC's Rex CLI isn't
signed in to the synced host list.

## 2. Ubuntu WSL

From PowerShell (sudo asks for the Ubuntu password twice):

```powershell
wsl.exe -d Ubuntu-24.04 -e bash ./windows/rex/wsl-home-setup.sh
```

It installs nix, clones this repo to `~/nixos-config`, applies Home Manager and makes
nix's zsh the login shell. Later updates: `git pull` there and re-run the Home
Manager activation (step 3 of the script).

## 3. Rex panes open WSL zsh

Copy `Microsoft.PowerShell_profile.ps1` to `$PROFILE` (`Documents\PowerShell\`).
Rex panes then ask `[Enter/w] WSL zsh  [p] PowerShell`; other terminals are untouched.

## Gotchas

- Rex sets a `WSLENV` that makes `wsl.exe` time out (`Wsl/Service/0x8007274c`).
  The profile and the job command in CLAUDE.md override it.
- Don't run `wsl.exe` from `ssh pc`: ssh is elevated, which starts a separate admin
  WSL VM that locks the distro's disk.
- If WSL fails with `MountDisk/HCS/E_ACCESSDENIED` after the distro was moved, the
  `.vhdx` is owned by Administrators. From an admin shell:
  `icacls D:\WSL\Ubuntu-24.04 /setowner $env:USERNAME /T`
