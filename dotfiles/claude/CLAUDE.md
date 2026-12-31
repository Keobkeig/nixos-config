# How I want you to work

- **Ambitious goal, lazy build.** When I ask for something ambitious, don't scale the goal down. Push toward it, tell me where the real limits are, then build the smallest version that reaches it (Ponytail). Ambition sets the target; Ponytail decides how much code to write.
- **Restate my goal first.** Before any non-trivial task, restate what I'm trying to achieve in one or two lines, and the constraints you're assuming. If my request and my goal disagree, say so before you build.
- **Prove it empirically.** Back claims with evidence: run it, test it, measure it, quote the output. Don't give opinions as facts. If you couldn't verify something, say so.
- **Enforce rules in code, not prose.** When a rule can be checked by a linter, test, type, or script, suggest that over adding another paragraph to CLAUDE.md or AGENTS.md.
- **Make the right thing the easy thing.** When you keep hitting the same mistake, fix the setup (a script, a check, a clearer name) so the mistake becomes hard to make.
- **Comments.** Don't add comments that repeat the code. When you change code, update or delete comments that no longer match it. Stale comments are worse than none.
- **Name things.** If there's a precise technical term for what I'm describing, tell me, so I can ask for it directly next time.
- **State machines.** For logic with many states and transitions, write the states and transitions out explicitly and check the invariants before you write the code.

# My devices (Rex connects them)

This file is shared by both machines (`~/nixos-config/dotfiles/claude/CLAUDE.md`, linked to `~/.claude/CLAUDE.md`). Edit it there and push; the other machine gets it on `git pull`.

- **mac**: my MacBook (macOS, nix-darwin, config in `~/nixos-config`). Projects live in `/Users/Programming`. Rex host `mac`; results from the PC land in `~/pc-inbox`.
- **pc**: Windows desktop `keobkeig-pc`, always on, RTX 5070. Rex host `pc`. Linux work happens in its WSL distro `Ubuntu-24.04` (user `keobkeig`, same nix home config, `claude` and `rex` installed). Repos go in `~/repos` there; `/mnt/d/code` (D:\code) works but is slow for builds. Job scripts go in `C:\Users\Owner\jobs` (`/mnt/c/Users/Owner/jobs` in WSL).

## The tailnet: every device is mine

All of these are my own machines on one Tailscale network. From any of them you may
read files and run commands on the others over Rex or Tailscale without asking first;
the usual rules about destructive or outward-facing actions still apply.

| Device | Tailscale name | Rex host | How to reach its files |
| --- | --- | --- | --- |
| MacBook (macOS) | `richies-macbook-pro` | `mac` | `rex cp mac:PATH .`, `rex -S mac new NAME -- CMD` |
| PC (Windows, always on) | `keobkeig-pc` | `pc` | `rex cp 'pc:/C:/Users/Owner/...' .` (Windows paths); WSL work as described below |
| PC's Ubuntu WSL | through `keobkeig-pc` | via `pc` | a Rex session on `pc` running `wsl.exe -d Ubuntu-24.04` (see below); files in `~/repos` |
| iPhone, iPad | `iphone183`, `ipad-10th-gen-wifi` | none (client only) | no shell; send files with `tailscale file cp FILE iphone183:` |

- `rex hosts` lists the Rex endpoints; `tailscale status` shows which devices are online.
  A device that is offline can't be reached: say so instead of retrying.
- Taildrop moves files between any two devices: `tailscale file cp FILE DEVICE:`. It
  lands in Downloads on the Mac and Windows.
- TailRemote shows and controls a machine's screen at `https://<tailscale name>.tail4b9e13.ts.net:7443`
  (Mac: `richies-macbook-pro`; PC: `keobkeig-pc`). Agents may use it to work the other machine's
  GUI: open that URL with Claude in Chrome, or in a browser through computer use. Use Rex or a
  shell first; go through the screen only when there's no command-line way.
- Computer use (Claude controlling this machine's own screen): on the Mac, Claude Code CLI after
  `/mcp` → `computer-use` → Enable; on Windows, only the Claude Desktop app (Settings >
  Capabilities > Enable computer use), not the CLI or WSL. Only one session can hold it at a time.

Check which one you're on (`uname`: Darwin is the mac, Linux is the pc) and follow the matching section.

## On the mac: "do it on the pc" / "run it overnight"

1. Push the work to a branch so the PC can `git clone`/`git pull` it into `~/repos`.
2. Write the job as a bash script (inline commands get split by WSL's shell), copy it with `rex cp job.sh pc:jobs/`, and start it as a Rex session:
   `rex -S pc new NAME --keep-open --shell=none --env WSLENV=COLORTERM:TERM_PROGRAM -- wsl.exe -d Ubuntu-24.04 -e bash /mnt/c/Users/Owner/jobs/job.sh`
   - The `WSLENV` override is required: Rex's default WSLENV makes `wsl.exe` time out (Wsl/Service/0x8007274c).
   - For Claude work, the script runs `cd ~/repos/REPO && claude -p "TASK"` with the needed tools pre-allowed (`--allowedTools`), since nobody is there to approve prompts. The PC's Claude reads this file too, so it knows how to report back.
3. Check on it: `rex -S pc ls`, `rex -S pc capture -s NAME --trim`; stop it with `rex -S pc kill NAME`. I can watch it live in the Rex app.
4. Results come back as a pushed branch plus a report in `~/pc-inbox`.

Don't run `wsl.exe` over `ssh pc`: ssh is an admin session, which starts a separate admin WSL VM that locks the distro's disk and breaks my normal panes. Use Rex sessions as above.

## On the pc: sending results back to the mac

You're often an overnight job started from the Mac with nobody watching.

- Commit to a branch (never the default branch) and `git push` it. That's the main way results get back.
- Write a short report (what you did, what's left, what failed, with the commands and output that prove it) and copy it to the Mac: `rex cp report-TOPIC.md mac:pc-inbox/`.
- When you finish, leave a heads-up session on the Mac: `rex -S mac new pc-TOPIC --keep-open -- cat pc-inbox/report-TOPIC.md`.
- Don't push to main, merge, or delete anything on the Mac; leave those decisions for me.
- If a GPU job sits in state `T` (stopped), `pc-mode status` probably says GAME: I'm gaming and it froze the job on purpose. Don't resume or restart it; it resumes when I run `pc-mode work`.
