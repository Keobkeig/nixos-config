#!/bin/sh
# macOS twin of the Windows YASB "?" help popup: keybinding list plus a
# clickable tiling toggle. Native AppleScript dialog, no extra dependencies.
# ponytail: display dialog is a proportional-font modal; swap for a SketchyBar
# popup if a bar ever lands on the Mac.

help='Alt+,  –  This help
Cmd+Ctrl+Shift+T  –  Toggle tiling on/off
Alt+Space  –  Raycast

Alt+H/J/K/L  –  Focus
Alt+Shift+H/J/K/L  –  Move window
Alt+1–5  –  Switch workspace
Alt+Shift+1–5  –  Send window to workspace
Alt+Enter  –  Open Rex
Alt+Shift+Q  –  Close window
Alt+Shift+Space  –  Tile or float
Alt+F  –  Fullscreen
Alt+R  –  Resize mode: H/J/K/L, Esc exits
Alt+Shift+R  –  Reload config'

choice=$(osascript - "$help" <<'APPLESCRIPT'
on run argv
  set r to display dialog (item 1 of argv) with title "AeroSpace" ¬
    buttons {"Toggle tiling", "Close"} default button "Close" cancel button "Close"
  return button returned of r
end run
APPLESCRIPT
) || exit 0

[ "$choice" = "Toggle tiling" ] && exec aerospace enable toggle
