-- Components/Toggle.lua
-- Modern pill switch. The entire row is clickable. Uses the accent color when
-- enabled and animates the knob between positions.

local Utilities = require("Core/Utilities")
local Theme = require("Core/Theme")
local Animation = require("Core/Animation")
local Common = require("Components/Common")

local Toggle = {}
Toggle.__index = Toggle

local TRACK_WIDTH = 42
local TRACK_HEIGHT = 24
local KNOB_SIZE = 18

function Toggle.new(parent, options, layoutOrder, config)
	options = options or {}
	local self = setmetatable({}, Toggle)
	self._cleanup = Common.cleanup()
	self._config = config
	self.SaveKey = options.SaveKey
	self._value = options.CurrentValue == true
	self._callback = options.Callback

	local theme = Theme.get()

	local row, labelHolder, valueHolder = Common.row(parent, layoutOrder, 40)
	self._cleanup:AddInstance(row)
	self.Instance = row
	valueHolder.Size = UDim2.fromOffset(TRACK_WIDTH, TRACK_HEIGHT)
	valueHolder.AnchorPoint = Vector2.new(1, 0.5)

	local label = Common.label(labelHolder, options.Name or "Toggle", theme)
	self._label = label

	-- Clickable surface covers the whole row
	local click = Utilities.create("TextButton", {
		Name = "ClickArea",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Text = "",
		AutoButtonColor = false,
		ZIndex = 4,
		Parent = row,
	})

	local track = Utilities.create("Frame", {
		Name = "Track",
		BackgroundColor3 = theme.Track,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(TRACK_WIDTH, TRACK_HEIGHT),
		BorderSizePixel = 0,
		Parent = row,
	})
	Utilities.corner(999, track)
	local stroke = Utilities.stroke(theme.Border, 1, 0, track)
	self._track = track
	self._stroke = stroke

	local knob = Utilities.create("Frame", {
		Name = "Knob",
		BackgroundColor3 = Color3.fromRGB(244, 244, 244),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(KNOB_SIZE, KNOB_SIZE),
		BorderSizePixel = 0,
		Parent = track,
	})
	Utilities.corner(999, knob)
	self._knob = knob

	-- Hover (dynamic so the colors follow the current on/off state & theme)
	for _, connection in ipairs(Common.hover(click, {
		Object = track,
		Normal = function()
			local t = Theme.get()
			return self._value and t.Accent or t.Track
		end,
		Hover = function()
			local t = Theme.get()
			return self._value and t.AccentHover or t.ElementHover
		end,
	})) do
		self._cleanup:AddConnection(connection)
	end

	self._cleanup:AddConnection(click.MouseButton1Click:Connect(function()
		self:Set(not self._value, true)
	end))

	self._cleanup:AddConnection(Theme.changed():Connect(function(newTheme)
		self:_applyTheme(newTheme)
	end))

	-- Restore from config
	if self._config and options.SaveKey and self._config:HasKey(options.SaveKey) then
		self._value = self._config:Get(options.SaveKey) == true
	end

	self:_render(false)

	return self
end

function Toggle:_render(animate)
	local theme = Theme.get()
	local trackColor = self._value and theme.Accent or theme.Track
	local knobPos = self._value and (TRACK_WIDTH - KNOB_SIZE - 3) or 3
	if animate then
		Animation.color(self._track, trackColor, 0.15)
		Animation.tween(self._knob, TweenInfo.new(0.18, Enum.EasingStyle.Quint), {
			Position = UDim2.new(0, knobPos, 0.5, 0),
		})
	else
		self._track.BackgroundColor3 = trackColor
		self._knob.Position = UDim2.new(0, knobPos, 0.5, 0)
	end
end

function Toggle:_applyTheme(theme)
	self._label.TextColor3 = theme.Text
	self._label.Font = theme.Font
	self._stroke.Color = theme.Border
	self:_render(false)
end

function Toggle:Set(value, fireCallback)
	value = value and true or false
	if value == self._value and fireCallback ~= true then
		return
	end
	self._value = value
	if self._config and self.SaveKey then
		self._config:Set(self.SaveKey, value)
	end
	self:_render(true)
	if fireCallback ~= false and self._callback then
		task.spawn(self._callback, value)
	end
end

function Toggle:Get()
	return self._value
end

function Toggle:Destroy()
	self._cleanup:Destroy()
end

return Toggle
