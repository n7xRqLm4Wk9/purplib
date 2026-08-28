-- Core/Theme.lua
-- Centralized theme. Components subscribe with Theme:bind(callback) and are
-- re-applied whenever the theme changes. Theme values are Color3s plus a few
-- font/number tokens.

local Signal = require("Core/Signal")
local Utilities = require("Core/Utilities")

local Theme = {}

-- The default "Dark" palette. Values intentionally use the guideline RGB
-- values from the specification, tuned into a layered dark surface system.
local DEFAULT_THEME = {
	Name = "Dark",

	-- Surfaces
	WindowBackground = Color3.fromRGB(15, 18, 17),
	TopBar = Color3.fromRGB(18, 21, 20),
	Sidebar = Color3.fromRGB(20, 23, 22),
	Content = Color3.fromRGB(17, 20, 19),
	Card = Color3.fromRGB(25, 28, 27),
	CardHover = Color3.fromRGB(30, 33, 32),
	Element = Color3.fromRGB(30, 33, 32),
	ElementHover = Color3.fromRGB(38, 41, 40),
	ElementPressed = Color3.fromRGB(45, 48, 47),
	ActiveItem = Color3.fromRGB(42, 32, 60),
	Track = Color3.fromRGB(38, 42, 40),

	-- Lines
	Border = Color3.fromRGB(43, 47, 45),
	BorderStrong = Color3.fromRGB(58, 62, 60),
	Divider = Color3.fromRGB(34, 38, 36),

	-- Text
	Text = Color3.fromRGB(241, 241, 241),
	SecondaryText = Color3.fromRGB(150, 154, 152),
	MutedText = Color3.fromRGB(115, 120, 118),

	-- Accent
	Accent = Color3.fromRGB(150, 80, 255),
	AccentHover = Color3.fromRGB(170, 105, 255),
	AccentPressed = Color3.fromRGB(130, 60, 235),
	AccentSoft = Color3.fromRGB(60, 42, 90),
	AccentText = Color3.fromRGB(241, 232, 255),

	-- Status
	Success = Color3.fromRGB(86, 204, 128),
	Warning = Color3.fromRGB(240, 180, 80),
	Error = Color3.fromRGB(232, 92, 98),
	Info = Color3.fromRGB(96, 165, 250),

	-- Typography
	Font = Enum.Font.GothamMedium,
	FontSemibold = Enum.Font.GothamSemibold,
	FontBold = Enum.Font.GothamBold,

	-- Metrics
	Corner = UDim.new(0, 10),
	CornerLarge = UDim.new(0, 16),
	CornerPill = UDim.new(1, 0),
}

local function deepEqual(a, b)
	for k, v in pairs(a) do
		local other = b[k]
		if typeof(v) == "Color3" and typeof(other) == "Color3" then
			if v.R ~= other.R or v.G ~= other.G or v.B ~= other.B then
				return false
			end
		else
			if other ~= v then
				return false
			end
		end
	end
	for k in pairs(b) do
		if a[k] == nil then
			return false
		end
	end
	return true
end

Theme._current = Utilities.deepCopy(DEFAULT_THEME)
Theme._changed = Signal.new()

function Theme.get()
	return Theme._current
end

function Theme.changed()
	return Theme._changed
end

-- Subscribe to theme changes. Returns an unsubscribe function.
function Theme.bind(callback)
	assert(type(callback) == "function", "Theme:bind expects a function")
	callback(Theme._current)
	return Theme._changed:Connect(callback)
end

function Theme.set(theme)
	local nextTheme
	if type(theme) == "string" then
		theme = string.lower(theme)
		if theme == "dark" or theme == "purp" then
			nextTheme = Utilities.deepCopy(DEFAULT_THEME)
		else
			Utilities.warn('Unknown theme "' .. tostring(theme) .. '"')
			return
		end
	elseif type(theme) == "table" then
		-- Start from defaults so missing keys remain sensible
		nextTheme = Utilities.deepCopy(DEFAULT_THEME)
		for key, value in pairs(theme) do
			nextTheme[key] = value
		end
		nextTheme.Name = theme.Name or "Custom"
	else
		Utilities.warn("Theme:set expects a table or theme name")
		return
	end

	if deepEqual(Theme._current, nextTheme) then
		return
	end

	Theme._current = nextTheme
	Theme._changed:Fire(nextTheme)
end

function Theme.reset()
	Theme.set("Dark")
end

return Theme
