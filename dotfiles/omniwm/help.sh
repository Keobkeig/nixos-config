#!/bin/sh
# Alt+, key list for OmniWM (twin of the PC's YASB "?" popup). OmniWM has no
# cheat sheet of its own; "All shortcuts" opens its Settings, which lists every action.

help='Alt+,  –  This help
Alt+Space  –  Raycast
Ctrl+Alt+Space  –  OmniWM command palette

Alt+H/J/K/L  –  Focus
Alt+Shift+H/J/K/L  –  Move window
Alt+1–9  –  Switch workspace
Alt+Shift+1–9  –  Send window to workspace
Alt+Enter  –  Open Rex
Alt+Shift+Q  –  Close window
Alt+Shift+Space  –  Tile or float
Alt+F  –  Fullscreen
Alt+/  –  Splits ⇄ scrolling columns
Alt+R  –  Resize mode: H/J/K/L, Esc exits
Alt+Shift+O  –  Overview of all windows
Alt+`  –  Drop-down terminal'

choice=$(osascript - "$help" <<'APPLESCRIPT'
on run argv
  set r to display dialog (item 1 of argv) with title "OmniWM" ¬
    buttons {"All shortcuts", "Close"} default button "Close" cancel button "Close"
  return button returned of r
end run
APPLESCRIPT
) || exit 0

[ "$choice" = "All shortcuts" ] && exec /opt/homebrew/bin/omniwmctl command open-settings
