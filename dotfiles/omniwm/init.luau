--!strict
-- Keys matching the PC's GlazeWM. A binding here overrides OmniWM's default for
-- the same chord; OmniWM's other defaults (Option+1-9 workspaces, Option+Shift+1-9
-- move to workspace, Option+Shift+O overview, Control+Option+Space palette) stay.
-- Commands are omniwmctl's, camelCased: `omniwmctl help` lists them.
local wm = omniwm
local set = wm.keymap.set

set("Option+Comma", wm.act.launch({ "/bin/sh", "-c", 'exec "$HOME/nixos-config/dotfiles/omniwm/help.sh"' }))

set("Option+H", wm.cmd.focus("left"))
set("Option+J", wm.cmd.focus("down"))
set("Option+K", wm.cmd.focus("up"))
set("Option+L", wm.cmd.focus("right"))

set("Option+Shift+H", wm.cmd.move("left"))
set("Option+Shift+J", wm.cmd.move("down"))
set("Option+Shift+K", wm.cmd.move("up"))
set("Option+Shift+L", wm.cmd.move("right"))

set("Option+Shift+Space", wm.cmd.toggleFocusedWindowFloating())
set("Option+F", wm.cmd.toggleFullscreen())
set("Option+Slash", wm.cmd.toggleWorkspaceLayout())
set("Option+Return", wm.act.launch({ "/usr/bin/open", "-a", "Rex" }))
set("Option+Shift+Q", wm.cmd.closeFocusedWindow())

-- Resize mode: H/J/K/L or arrows, Escape leaves.
local resize = wm.keymap.mode("resize")
set("Option+R", resize)
local held = { mode = "resize", repeatWhileHeld = true }
for _, key in { "H", "Left" } do set(key, wm.cmd.resize("horizontal", "shrink"), held) end
for _, key in { "L", "Right" } do set(key, wm.cmd.resize("horizontal", "grow"), held) end
for _, key in { "J", "Down" } do set(key, wm.cmd.resize("vertical", "shrink"), held) end
for _, key in { "K", "Up" } do set(key, wm.cmd.resize("vertical", "grow"), held) end
