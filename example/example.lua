--[[
    Purp - Example / Test Script
    ----------------------------
    Exercises every major feature of the library so you can visually verify
    the UI. Load this with your executor after building:

        -- From file (after running `python build/build.py`):
        local Purp = loadstring(readfile("purplib.lua"))()

        -- Or directly from the repo build output:
        local Purp = loadstring(readfile("build/purplib.lua"))()

    Mobile and PC are both supported automatically.
]]

--------------------------------------------------------------------
-- 1. Load the library
--------------------------------------------------------------------
-- Standard Rayfield-style loadstring from the raw GitHub file:
local Purp = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/n7xRqLm4Wk9/purplib/main/build/purplib.lua"
))()

-- During development you can pin to the branch instead:
-- local Purp = loadstring(game:HttpGet(
--     "https://raw.githubusercontent.com/n7xRqLm4Wk9/purplib/arena/01a03983-purplib/build/purplib.lua"
-- ))()

--------------------------------------------------------------------
-- 2. Create the main window
--------------------------------------------------------------------
local Window = Purp:CreateWindow({
    Name = "Purp",
    LoadingTitle = "Purp",
    LoadingSubtitle = "Modern UI Library",
    ConfigurationSaving = {
        Enabled = true,
        FileName = "Purp_Example",
        Folder = "Purp",
    },
    Keybind = "RightShift", -- toggles the window
})

--------------------------------------------------------------------
-- 3. Build tabs
--------------------------------------------------------------------
local HomeTab     = Window:CreateTab("Home", "home", "Welcome back. Choose a category to get started.")
local FarmTab     = Window:CreateTab("Farm", "sprout", "Automated farming controls.")
local ProgressTab = Window:CreateTab("Progress", "trending-up")
local ProtectTab  = Window:CreateTab("Protection", "shield-check", "Stay safe while playing.")
local DisputeTab  = Window:CreateTab("Dispute", "swords")
local FusionTab   = Window:CreateTab("Fusion", "zap")
local ESPTab      = Window:CreateTab("ESPs", "eye")
local ServerTab   = Window:CreateTab("Server Hop", "server")
local PredictTab  = Window:CreateTab("Predictions", "git-branch")
local WeatherTab  = Window:CreateTab("Weather", "cloud")
local EventTab    = Window:CreateTab("Event", "calendar")
local WebhookTab  = Window:CreateTab("Webhook", "link")
local SettingsTab = Window:CreateTab("Settings", "settings", "Configure Purp to your liking.")

--------------------------------------------------------------------
-- 4. Home tab content
--------------------------------------------------------------------
local GeneralSection = HomeTab:CreateSection("General")

local enabledToggle = GeneralSection:CreateToggle({
    Name = "Enable Purp",
    CurrentValue = true,
    SaveKey = "enabled",
    Callback = function(value)
        print("Purp enabled:", value)
    end,
})

GeneralSection:CreateToggle({
    Name = "Auto-update",
    CurrentValue = false,
    SaveKey = "autoUpdate",
    Callback = function(v) print("Auto-update:", v) end,
})

GeneralSection:CreateSlider({
    Name = "Speed",
    Range = { 16, 100 },
    Increment = 1,
    CurrentValue = 50,
    Suffix = " studs/s",
    SaveKey = "speed",
    Callback = function(v) print("Speed:", v) end,
})

GeneralSection:CreateDropdown({
    Name = "Difficulty",
    Options = { "Easy", "Normal", "Hard", "Nightmare" },
    CurrentValue = "Normal",
    SaveKey = "difficulty",
    Callback = function(option) print("Difficulty:", option) end,
})

GeneralSection:CreateInput({
    Name = "Username",
    PlaceholderText = "Enter username...",
    SaveKey = "username",
    Callback = function(text, enterPressed)
        print("Username:", text, "enter:", enterPressed)
    end,
})

GeneralSection:CreateKeybind({
    Name = "Toggle UI",
    DefaultKey = "RightShift",
    Mode = "Toggle",
    Callback = function(key) print("Bound to:", key and key.Name) end,
})

GeneralSection:CreateButton({
    Name = "Execute",
    Callback = function()
        Purp:Notify({
            Title = "Executed",
            Content = "The action ran successfully.",
            Type = "Success",
            Duration = 3,
        })
    end,
})

GeneralSection:CreateParagraph({
    Title = "Tip",
    Content = "Every control above supports :Set() and :Get() for programmatic use. Values are also persisted when ConfigurationSaving is enabled.",
})

local AppearanceSection = HomeTab:CreateSection("Appearance")
AppearanceSection:CreateLabel("Accent color can be customized through Purp:SetTheme().")
AppearanceSection:CreateButton({
    Name = "Reset to default theme",
    Callback = function()
        Purp:SetTheme("Dark")
        Purp:Notify({ Title = "Theme", Content = "Reset to Dark.", Type = "Info", Duration = 2 })
    end,
})
AppearanceSection:CreateButton({
    Name = "Use custom purple accent",
    Callback = function()
        Purp:SetTheme({ Accent = Color3.fromRGB(120, 60, 220) })
    end,
})

--------------------------------------------------------------------
-- 5. Farm tab - toggles/sliders/dropdowns
--------------------------------------------------------------------
local farmSection = FarmTab:CreateSection("Automation")
farmSection:CreateToggle({ Name = "Auto harvest", CurrentValue = true, SaveKey = "harvest" })
farmSection:CreateToggle({ Name = "Auto replant", CurrentValue = true, SaveKey = "replant" })
farmSection:CreateToggle({ Name = "Auto sell", CurrentValue = false, SaveKey = "autosell" })
farmSection:CreateSlider({ Name = "Radius", Range = { 10, 500 }, Increment = 5, CurrentValue = 100, Suffix = " studs", SaveKey = "radius" })
farmSection:CreateSlider({ Name = "Delay", Range = { 0, 2 }, Increment = 0.1, CurrentValue = 0.5, Suffix = "s", SaveKey = "delay" })
farmSection:CreateDropdown({
    Name = "Crop",
    Options = { "Wheat", "Corn", "Carrot", "Tomato", "Pumpkin" },
    CurrentValue = "Wheat",
    SaveKey = "crop",
})

local farmActions = FarmTab:CreateSection("Actions")
farmActions:CreateButton({
    Name = "Start farming",
    Callback = function()
        Purp:Notify({ Title = "Farming", Content = "Started farming loop.", Type = "Info" })
    end,
})
farmActions:CreateButton({
    Name = "Stop",
    Callback = function()
        Purp:Notify({ Title = "Farming", Content = "Stopped.", Type = "Warning" })
    end,
})

--------------------------------------------------------------------
-- 6. Protection tab - toggles + paragraph
--------------------------------------------------------------------
local protection = ProtectTab:CreateSection("Anti-flag")
protection:CreateToggle({ Name = "Safe mode", CurrentValue = true, SaveKey = "safemode" })
protection:CreateToggle({ Name = "Randomize inputs", CurrentValue = false, SaveKey = "random" })
protection:CreateSlider({ Name = "Reaction delay", Range = { 0, 1000 }, Increment = 50, CurrentValue = 200, Suffix = " ms", SaveKey = "reaction" })
protection:CreateParagraph({
    Title = "About",
    Content = "Protection features add randomized timing and human-like behavior patterns.",
})

--------------------------------------------------------------------
-- 7. ESP tab - multi-select dropdown
--------------------------------------------------------------------
local espSection = ESPTab:CreateSection("Visuals")
espSection:CreateToggle({ Name = "Enabled", CurrentValue = false, SaveKey = "espEnabled" })
espSection:CreateToggle({ Name = "Names", CurrentValue = true, SaveKey = "espNames" })
espSection:CreateToggle({ Name = "Boxes", CurrentValue = true, SaveKey = "espBoxes" })
espSection:CreateToggle({ Name = "Tracer lines", CurrentValue = false, SaveKey = "espTracers" })
espSection:CreateDropdown({
    Name = "Team filter",
    Options = { "All", "Enemies", "Friends", "Team" },
    CurrentValue = "Enemies",
    SaveKey = "espTeam",
})
espSection:CreateSlider({ Name = "Max distance", Range = { 50, 5000 }, Increment = 50, CurrentValue = 1000, Suffix = " studs", SaveKey = "espDist" })

--------------------------------------------------------------------
-- 8. Settings tab - keybinds, theme, config
--------------------------------------------------------------------
local settingsUI = SettingsTab:CreateSection("Interface")
settingsUI:CreateKeybind({ Name = "Toggle window", DefaultKey = "RightShift", Mode = "Toggle" })
settingsUI:CreateKeybind({ Name = "Quick menu", DefaultKey = "Tab", Mode = "Hold" })
settingsUI:CreateDropdown({
    Name = "Notification position",
    Options = { "TopRight", "TopLeft", "BottomRight", "BottomLeft", "Top", "Bottom" },
    CurrentValue = "TopRight",
    Callback = function(pos)
        Purp:Notify({
            Title = "Notifications",
            Content = "Position changed to " .. tostring(pos),
            Position = pos,
            Duration = 2,
        })
    end,
})

local settingsAbout = SettingsTab:CreateSection("About")
settingsAbout:CreateParagraph({
    Title = "Purp " .. Purp.Version,
    Content = "A modern, Rayfield-style Roblox UI library with a dark purple identity. Built with a reusable component architecture, centralized theming and smooth animations.",
})
settingsAbout:CreateLabel("Icons by Lucide, rendered programmatically.")
settingsAbout:CreateButton({
    Name = "Show all notification types",
    Callback = function()
        Purp:Notify({ Title = "Success", Content = "Something worked.", Type = "Success", Duration = 2 })
        task.wait(0.3)
        Purp:Notify({ Title = "Warning", Content = "Be careful.", Type = "Warning", Duration = 2 })
        task.wait(0.3)
        Purp:Notify({ Title = "Error", Content = "Something went wrong.", Type = "Error", Duration = 2 })
        task.wait(0.3)
        Purp:Notify({ Title = "Info", Content = "Here is some information.", Type = "Info", Duration = 2 })
    end,
})

--------------------------------------------------------------------
-- 9. Programmatic control demo (drives the Home tab controls)
--------------------------------------------------------------------
task.wait(1)
enabledToggle:Set(false)
task.wait(0.5)
enabledToggle:Set(true)

--------------------------------------------------------------------
-- 10. Welcome notification
--------------------------------------------------------------------
Purp:Notify({
    Title = "Welcome to Purp",
    Content = "Press RightShift to toggle the window. Explore every tab to see the components in action.",
    Type = "Success",
    Duration = 6,
    Position = "TopRight",
})
