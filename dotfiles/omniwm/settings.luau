--!strict
-- OmniWM settings. Omitted keys keep OmniWM's defaults; keys live in init.luau.
-- Saving this file reloads it. Reference: https://omniwm.app/config/settings-reference/
local settings: OmniWMSettings = {
    general = {
        -- dwindle = i3/GlazeWM-style splits, like the PC. Option+/ flips a
        -- workspace to niri's scrolling columns and back.
        defaultLayoutType = "dwindle",
    },
    -- Same gaps as the PC's GlazeWM.
    gaps = {
        size = 12,
        outer = { left = 16, right = 16, top = 12, bottom = 16 },
    },
    -- Catppuccin Macchiato mauve.
    borders = {
        enabled = true,
        width = 3,
        color = { red = 0.776, green = 0.627, blue = 0.965, alpha = 1 },
    },
    -- GlazeWM's float rules.
    appRules = {
        { bundleId = "us.zoom.xos", layout = "float" },
        { bundleId = "com.hnc.Discord", layout = "float" },
        { bundleId = "com.valvesoftware.steam", layout = "float" },
    },
}
return settings
