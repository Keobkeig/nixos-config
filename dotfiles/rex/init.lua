-- Migrated from tmux, Herdr, Ghostty and iTerm2.
-- tmux/Herdr conflicts: Herdr's bindings kept (same actions in both).
-- ctrl+a>f left free for a project jumper.

-- Prefix pass-through (tmux.conf:20)
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- Herdr: panes
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("alt+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("alt+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("alt+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })
rex.bind("alt+l", "pane.focus", { direction = "right" })
rex.bind("ctrl+a>tab", "pane.focus_next")
rex.bind("ctrl+a>shift+tab", "pane.focus_previous")
rex.bind("ctrl+a>shift+h", "pane.move", { direction = "left" })
rex.bind("ctrl+a>shift+j", "pane.move", { direction = "down" })
rex.bind("ctrl+a>shift+k", "pane.move", { direction = "up" })
rex.bind("ctrl+a>shift+l", "pane.move", { direction = "right" })
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>v", "pane.split", { direction = "right" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>s", "pane.split", { direction = "down" })
rex.bind("ctrl+a>x", "pane.close")
rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+a>shift+p", "pane.rename")

-- Herdr: resize mode
rex.mode("resize", { exclusive = true })
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/escape", "client.mode.exit")
rex.bind("ctrl+a>shift+r", "client.mode.enter", { name = "resize" })
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })

-- Herdr: tabs
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>p", "client.tab.previous")
rex.bind("ctrl+a>shift+t", "client.tab.rename")
rex.bind("ctrl+a>shift+x", "client.tab.close")
rex.bind("ctrl+a>1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+a>2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+a>3", "client.tab.goto", { index = 3 })
rex.bind("ctrl+a>4", "client.tab.goto", { index = 4 })
rex.bind("ctrl+a>5", "client.tab.goto", { index = 5 })
rex.bind("ctrl+a>6", "client.tab.goto", { index = 6 })
rex.bind("ctrl+a>7", "client.tab.goto", { index = 7 })
rex.bind("ctrl+a>8", "client.tab.goto", { index = 8 })
rex.bind("ctrl+a>9", "client.tab.goto", { index = 9 })
rex.bind("alt+1", "client.tab.goto", { index = 1 })
rex.bind("alt+2", "client.tab.goto", { index = 2 })
rex.bind("alt+3", "client.tab.goto", { index = 3 })
rex.bind("alt+4", "client.tab.goto", { index = 4 })
rex.bind("alt+5", "client.tab.goto", { index = 5 })
rex.bind("alt+6", "client.tab.goto", { index = 6 })
rex.bind("alt+7", "client.tab.goto", { index = 7 })
rex.bind("alt+8", "client.tab.goto", { index = 8 })
rex.bind("alt+9", "client.tab.goto", { index = 9 })

-- Herdr: sessions (workspaces)
rex.bind("ctrl+a>w", "session.switch")
rex.bind("ctrl+a>g", "session.switch")
rex.bind("ctrl+a>shift+n", "session.new")
rex.bind("ctrl+a>shift+w", "session.rename")
rex.bind("ctrl+a>shift+d", "session.close")
rex.bind("ctrl+a>,", "session.previous")
rex.bind("ctrl+a>.", "session.next")

-- Herdr: app
rex.bind("ctrl+a>r", "client.config.reload")

-- Project jumper (replaces the tmux sessionizer): pick a project on this
-- machine or a host, then go to its session, creating it in that folder if needed.
-- Windows doesn't set HOME; there, only the PC's own projects are listed.
local WINDOWS = os.getenv("OS") == "Windows_NT"
local HERE = WINDOWS and "pc" or "mac"
local HOME = os.getenv("HOME") or os.getenv("USERPROFILE") or ""
local local_roots = { "/Users/Programming", HOME .. "/code", HOME .. "/projects", HOME .. "/src", HOME .. "/dev" }
local local_projects = { HOME .. "/nixos-config" }
-- Rex host label -> ssh alias and project roots (PowerShell on the PC).
local pc_roots = { [[D:\code]] }
local host_roots = WINDOWS and {} or { pc = { ssh = "pc", roots = pc_roots } }

local function basename(p) return (p:gsub("[/\\]+$", ""):match("([^/\\]+)$")) end

-- PowerShell that prints each project folder under the given roots.
local function ps_list(roots)
  local quoted = {}
  for _, root in ipairs(roots) do quoted[#quoted + 1] = "'" .. root .. "'" end
  return "Get-ChildItem -Directory " .. table.concat(quoted, ",") .. " | Where-Object Name -notlike '.*' | ForEach-Object FullName"
end

local function list_projects()
  local items = {}
  local function add(host, dir)
    items[#items + 1] = { id = host .. "|" .. dir, title = basename(dir), subtitle = dir,
      detail = host, icon = host == HERE and "folder" or "server" }
  end
  local argv
  if WINDOWS then
    argv = { "powershell.exe", "-NoProfile", "-Command", ps_list(pc_roots) }
  else
    argv = { "find" }
    for _, r in ipairs(local_roots) do argv[#argv + 1] = r end
    for _, a in ipairs({ "-mindepth", "1", "-maxdepth", "1", "-type", "d", "!", "-name", ".*" }) do argv[#argv + 1] = a end
  end
  local r = rex.exec(argv, { timeout = 5, stderr = false })
  local dirs = {}
  for line in ((r and r.stdout) or ""):gmatch("[^\r\n]+") do dirs[#dirs + 1] = line end
  table.sort(dirs, function(a, b) return basename(a):lower() < basename(b):lower() end)
  for _, d in ipairs(local_projects) do add(HERE, d) end
  for _, d in ipairs(dirs) do add(HERE, d) end
  -- ponytail: one ssh per host per open (~1s); cache if hosts multiply.
  for label, h in pairs(host_roots) do
    local rr = rex.exec({ "ssh", "-o", "BatchMode=yes", "-o", "ConnectTimeout=4", h.ssh, ps_list(h.roots) },
      { timeout = 8, stderr = false })
    for line in ((rr and rr.ok and rr.stdout) or ""):gmatch("[^\r\n]+") do add(label, line) end
  end
  return items
end

rex.action{
  name = "project_jump",
  title = "Open Project…",
  keywords = "sessionizer project jump cd folder",
  args = { project = "string?" },
  run = function(ctx, args)
    local id = args.project
    if id == nil then
      local why
      id, why = rex.ui.pick{ title = "Open project", placeholder = "Filter projects", items = list_projects() }
      if id == nil then return end
    end
    local host, dir = id:match("^([^|]+)|(.+)$")
    if host == nil then error("project must look like host|path", 0) end
    local srv = rex
    if host ~= HERE then
      local ok, s = pcall(rex.server, host)
      if not ok then error("Rex can't reach host " .. host .. ". Add it in Rex with Add Remote Host….", 0) end
      srv = s
    end
    local name = basename(dir)
    local list, err = srv.call("session.list", {})
    if list == nil then error(err, 0) end
    local session_id
    for _, s in ipairs(list.sessions or {}) do
      if s.label == name then session_id = s.session_id end
    end
    if session_id == nil then
      local created, cerr = srv.call("session.create", { label = name, initial_windows = { {
        layout = rex.layout.block{ flavor = "com.superlogical.terminal.shell", options = { cwd = dir } },
      } } })
      if created == nil then error(cerr, 0) end
      session_id = created.session_id
    end
    if ctx.client_id then rex.client.queue("session.select", { session_id = session_id }) end
    return { session_id = session_id }
  end,
}
rex.bind("ctrl+a>f", "project_jump")

-- iTerm2: shift+enter sends "\n" (linefeed = ctrl+j)
rex.bind("shift+enter", "pane.send_key", { key = "ctrl+j" })
