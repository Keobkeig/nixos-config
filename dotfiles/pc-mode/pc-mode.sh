#!/usr/bin/env bash
# pc-mode: switch the PC's WSL between gaming and working.
#
#   WORK --game--> GAME   freeze (SIGSTOP) every WSL process with the GPU open, start a watcher
#                         that freezes new ones every 5s
#   GAME --work--> WORK   stop the watcher, SIGCONT only the processes we froze
#   GAME --evict-> GAME   SIGKILL the frozen processes: frees their VRAM, loses their progress
#
# Invariants: the watcher runs iff mode is GAME; we only resume what we froze, matched by
# pid + start time so a recycled pid is never resumed.
set -euo pipefail

STATE=${XDG_STATE_HOME:-$HOME/.local/state}/pc-mode
FROZEN=$STATE/frozen   # lines: "pid starttime"
mkdir -p "$STATE"
touch "$FROZEN"

starttime() { sed 's/.*) //' "/proc/$1/stat" 2>/dev/null | cut -d' ' -f20; }
proc_state() { sed 's/.*) //' "/proc/$1/stat" 2>/dev/null | cut -d' ' -f1; }

# WSL processes using the GPU hold /dev/dxg open.
gpu_pids() {
	find /proc/[0-9]*/fd -maxdepth 1 -lname /dev/dxg 2>/dev/null |
		cut -d/ -f3 | sort -un | grep -vxE "$$|${BASHPID}" || true
}

# A systemd user unit, so the watcher outlives the wsl.exe call that started it.
UNIT=pc-mode-watch
in_game() { systemctl --user is-active --quiet "$UNIT"; }

freeze_new() {
	local pid st
	for pid in $(gpu_pids); do
		st=$(starttime "$pid") || continue
		[[ -n $st ]] || continue
		grep -qx "$pid $st" "$FROZEN" && continue
		# Already stopped by someone else (Ctrl-Z, a debugger): not ours to resume later.
		[[ $(proc_state "$pid") == T ]] && continue
		kill -STOP "$pid" 2>/dev/null && echo "$pid $st" >>"$FROZEN" &&
			echo "froze $pid $(tr '\0' ' ' </proc/"$pid"/cmdline | cut -c1-90)"
	done
}

# shellcheck disable=SC2016 # PowerShell code, not shell
vram() {
	powershell.exe -NoProfile -Command '
		(Get-Counter "\GPU Process Memory(*)\Dedicated Usage").CounterSamples |
		? CookedValue -gt 200MB | % {
			$p = [int]$_.InstanceName.Split("_")[1]
			$n = (Get-Process -Id $p -EA 0).Name; if ($n -eq "vmwp") { $n = "vmwp (WSL)" }
			"{0,6:N2} GB  {1}" -f ($_.CookedValue / 1GB), $n
		} | sort -desc' 2>/dev/null | tr -d '\r'
}

status() {
	if in_game; then echo "mode: GAME"; else echo "mode: WORK"; fi
	local n
	n=$(grep -c . "$FROZEN" || true)
	echo "frozen: $n process(es)"
	echo "VRAM by process:"
	vram
}

case ${1:-status} in
game)
	freeze_new
	in_game || systemd-run --user --quiet --collect --unit="$UNIT" "$(readlink -f "$0")" _watch
	status
	echo "Frozen jobs keep their VRAM. 'pc-mode evict' kills them if the game needs it."
	;;
_watch)
	while sleep 5; do freeze_new >/dev/null; done
	;;
work)
	systemctl --user stop "$UNIT" 2>/dev/null || true
	while read -r pid st; do
		[[ $(starttime "$pid") == "$st" ]] && kill -CONT "$pid" && echo "resumed $pid"
	done <"$FROZEN"
	: >"$FROZEN"
	status
	;;
evict)
	while read -r pid st; do
		[[ $(starttime "$pid") == "$st" ]] && kill -KILL "$pid" && echo "killed $pid"
	done <"$FROZEN"
	: >"$FROZEN"
	status
	;;
status) status ;;
*)
	echo "usage: pc-mode [game|work|evict|status]" >&2
	exit 2
	;;
esac
