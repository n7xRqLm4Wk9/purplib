-- Components/Slider.lua
-- Thin rounded track with an accent-colored filled portion, circular knob and
-- a value readout. Supports click-to-position and drag, with optional integer
-- or decimal increments and suffix.

local UserInputService = game:GetService("UserInputService")

local Utilities = require("Core/Utilities")
local Theme = require("Core/Theme")
local Animation = require("Core/Animation")
local Common = require("Components/Common")

local Slider = {}
Slider.__index = Slider

local ROW_HEIGHT = 44

function Slider.new(parent, options, layoutOrder, config)
	options = options or {}
	local self = setmetatable({}, Slider)
	self._cleanup = Common.cleanup()
	self._config = config
	self.SaveKey = options.SaveKey

	self._range = options.Range or { 0, 100 }
	self._min = self._range[1]
	self._max = self._range[2]
	self._increment = options.Increment or 1
	self._suffix = options.Suffix or ""
	self._callback = options.Callback

	local current = options.CurrentValue or self._min
	current = Utilities.clamp(current, self._min, self._max)
	if self._config and options.SaveKey and self._config:HasKey(options.SaveKey) then
		current = Utilities.clamp(self._config:Get(options.SaveKey), self._min, self._max)
	end
	self._value = current

	local theme = Theme.get()

	local row = Utilities.create("Frame", {
		Name = "PurpSlider",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, ROW_HEIGHT),
		LayoutOrder = layoutOrder or 0,
		Parent = parent,
	})
	self._cleanup:AddInstance(row)
	self.Instance = row

	-- Top row: name + value
	local nameLabel = Utilities.create("TextLabel", {
		Name = "Name",
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 14,
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = options.Name or "Slider",
		Size = UDim2.new(1, -80, 0, 20),
		Position = UDim2.fromOffset(0, 0),
		Parent = row,
	})
	self._nameLabel = nameLabel

	local valueLabel = Utilities.create("TextLabel", {
		Name = "Value",
		BackgroundTransparency = 1,
		Font = theme.FontSemibold,
		TextSize = 14,
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		Size = UDim2.fromOffset(70, 20),
		Position = UDim2.new(1, -70, 0, 0),
		Parent = row,
	})
	self._valueLabel = valueLabel

	-- Track
	local track = Utilities.create("Frame", {
		Name = "Track",
		BackgroundColor3 = theme.Track,
		Size = UDim2.new(1, 0, 0, 6),
		Position = UDim2.fromOffset(0, 30),
		BorderSizePixel = 0,
		Parent = row,
	})
	Utilities.corner(999, track)
	local stroke = Utilities.stroke(theme.Border, 1, 0.6, track)
	self._track = track
	self._stroke = stroke

	local fill = Utilities.create("Frame", {
		Name = "Fill",
		BackgroundColor3 = theme.Accent,
		Size = UDim2.new(0, 0, 1, 0),
		BorderSizePixel = 0,
		Parent = track,
	})
	Utilities.corner(999, fill)
	self._fill = fill

	local knob = Utilities.create("Frame", {
		Name = "Knob",
		BackgroundColor3 = Color3.fromRGB(245, 245, 245),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BorderSizePixel = 0,
		Parent = track,
	})
	Utilities.corner(999, knob)
	self._knob = knob

	-- Hit area slightly larger than the track for mobile friendliness
	local hit = Utilities.create("TextButton", {
		Name = "HitArea",
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 24),
		Position = UDim2.fromOffset(0, 21),
		Parent = row,
	})

	local dragging = false

	local function setFromX(absoluteX)
		local trackPos = track.AbsolutePosition.X
		local trackSize = track.AbsoluteSize.X
		if trackSize <= 0 then
			return
		end
		local rawT = Utilities.clamp((absoluteX - trackPos) / trackSize, 0, 1)
		local raw = Utilities.lerp(self._min, self._max, rawT)
		local snapped
		if self._increment and self._increment > 0 then
			snapped = self._min + math.floor((raw - self._min) / self._increment + 0.5) * self._increment
			snapped = Utilities.clamp(snapped, self._min, self._max)
		else
			snapped = raw
		end
		self:Set(snapped, true)
	end

	self._cleanup:AddConnection(hit.MouseButton1Down:Connect(function(x)
		dragging = true
		setFromX(x)
	end))

	self._cleanup:AddConnection(UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			if input.UserInputState == Enum.UserInputState.Change then
				setFromX(input.Position.X)
			end
		end
	end))

	self._cleanup:AddConnection(UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
		end
	end))

	self._cleanup:AddConnection(Theme.changed():Connect(function(newTheme)
		self:_applyTheme(newTheme)
	end))

	self:_render(false)
	if self._callback then
		task.spawn(self._callback, self._value)
	end

	return self
end

function Slider:_render(animate)
	local t = Utilities.clamp(
		Utilities.inverseLerp(self._min, self._max, self._value),
		0, 1
	)
	local fillSize = UDim2.new(t, 0, 1, 0)
	local knobPos = UDim2.new(t, 0, 0.5, 0)
	if animate then
		Animation.tween(self._fill, TweenInfo.new(0.08), { Size = fillSize })
		Animation.tween(self._knob, TweenInfo.new(0.08), { Position = knobPos })
	else
		self._fill.Size = fillSize
		self._knob.Position = knobPos
	end
	local decimals = Utilities.decimalCount(self._increment)
	self._valueLabel.Text = Utilities.formatNumber(self._value) .. self._suffix
end

function Slider:_applyTheme(theme)
	self._nameLabel.TextColor3 = theme.Text
	self._nameLabel.Font = theme.Font
	self._valueLabel.TextColor3 = theme.Text
	self._valueLabel.Font = theme.FontSemibold
	self._track.BackgroundColor3 = theme.Track
	self._stroke.Color = theme.Border
	self._fill.BackgroundColor3 = theme.Accent
end

function Slider:Set(value, fireCallback)
	value = Utilities.clamp(tonumber(value) or self._min, self._min, self._max)
	if self._increment and self._increment > 0 then
		value = self._min + math.floor((value - self._min) / self._increment + 0.5) * self._increment
	end
	value = Utilities.clamp(value, self._min, self._max)
	self._value = value
	if self._config and self.SaveKey then
		self._config:Set(self.SaveKey, value)
	end
	self:_render(true)
	if fireCallback ~= false and self._callback then
		task.spawn(self._callback, value)
	end
end

function Slider:Get()
	return self._value
end

function Slider:Destroy()
	self._cleanup:Destroy()
end

return Slider
