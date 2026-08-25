-- Purp - Modern Roblox UI Library
-- Entry point. Build produces a single loadstring-ready file that returns
-- this table.
--
--    local Purp = loadstring(readfile("purplib.lua"))()
--    local Window = Purp:CreateWindow({ Name = "Purp" })
--    local Tab = Window:CreateTab("Home", "home")
--    local Section = Tab:CreateSection("General")
--    Section:CreateToggle({ Name = "Enabled", Callback = print })

local Utilities = require("Core/Utilities")
local Theme = require("Core/Theme")
local Notification = require("Core/Notification")
local Window = require("Window/Window")
local Icon = require("Core/Icon")

local Purp = {}
Purp.__index = Purp
Purp.Version = "1.0.0"
Purp.Name = "Purp"

-- Expose theming
Purp.Theme = Theme
Purp.Flags = {}

-- Set the active theme. Accepts "Dark", a theme name string, or a table of
-- overrides.
function Purp:SetTheme(theme)
	Theme.set(theme)
end

function Purp:GetTheme()
	return Theme.get()
end

-- Create the main window. Options:
--   Name              Window title (default "Purp")
--   LoadingTitle      Alias for Name
--   LoadingSubtitle   Subtitle shown under the title
--   Subtitle          Alias for LoadingSubtitle
--   Keybind           KeyCode/name that toggles window visibility
--   ConfigurationSaving = { Enabled = true, FileName = "...", Folder = "..." }
function Purp:CreateWindow(options)
	options = options or {}
	return Window.new(self, options)
end

-- Fire a notification. Options:
--   Title     string
--   Content   string
--   Type      "Success" | "Error" | "Warning" | "Info"
--   Duration  seconds (0 = sticky)
--   Position  "TopRight" (default) | "TopLeft" | "BottomRight" | "BottomLeft"
function Purp:Notify(options)
	return Notification.Notify(options)
end

-- Convenience helper: list the names of every built-in Lucide icon.
function Purp:Icons()
	return Icon.list()
end

-- Convenience helper to check whether a named icon exists.
function Purp:HasIcon(name)
	return Icon.has(name)
end

-- Destroy any active Purp windows (not normally needed; call Window:Destroy).
function Purp:Destroy()
	-- No global state beyond what windows own; this is a hook for future use.
end

return Purp
