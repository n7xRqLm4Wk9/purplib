-- Components/Keybind.lua
-- Shows the current bound key and lets the user click then press a key to
-- rebind. Supports mouse buttons and standard KeyCodes. Can optionally toggle
-- the parent window when the key is pressed globally.

local UserInputService = game:GetService("UserInputService")

local Utilities = require("Core/Utilities")
local Theme = require("Core/Theme")
local Animation = require("Core/Animation")
local Common = require("Components/Common")

local Keybind = {}
Keybind.__index = Keybind

local ROW_HEIGHT = 38

function Keybind.new(parent, options, layoutOrder, context)
	options = options or {}
	local self = setmetatable({}, Keybind)
	self._cleanup = Common.cleanup()
	self._config = context and context.config
	self._window = context and context.window
	self.SaveKey = options.SaveKey
	self._callback = options.Callback
	self._listening = false
	self._mode = options.Mode or "Hold" -- "Hold", "Toggle", "Always"
	self._default = options.DefaultKey or options.Key or Enum.KeyCode.Unknown
	self._key = Utilities.findEnumKeyCode(self._default) or Enum.KeyCode.Unknown

	if self._config and options.SaveKey and self._config:HasKey(options.SaveKey) then
		local saved = self._config:Get(options.SaveKey)
		local found = Utilities.findEnumKeyCode(saved)
		if found then
			self._key = found
		end
	end

	local theme = Theme.get()

	local row, labelHolder, valueHolder = Common.row(parent, layoutOrder, ROW_HEIGHT)
	valueHolder.Size = UDim2.fromOffset(90, 30)
	valueHolder.AnchorPoint = Vector2.new(1, 0.5)
	self._cleanup:AddInstance(row)
	self.Instance = row

	local label = Common.label(labelHolder, options.Name or "Keybind", theme)
	self._label = label

	local button = Utilities.create("TextButton", {
		Name = "KeyButton",
		BackgroundColor3 = theme.Element,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		Text = "",
		Parent = valueHolder,
	})
	Utilities.corner(8, button)
	local stroke = Utilities.stroke(theme.Border, 1, 0, button)
	self._button = button
	self._stroke = stroke

	local keyLabel = Utilities.create("TextLabel", {
		Name = "KeyLabel",
		BackgroundTransparency = 1,
		Font = theme.FontSemibold,
		TextSize = 13,
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		Size = UDim2.new(1, -8, 1, 0),
		Text = "",
		Parent = button,
	})
	self._keyLabel = keyLabel

	for _, c in ipairs(Common.hover(button, {
		Object = button,
		Normal = theme.Element,
		Hover = theme.ElementHover,
	})) do
		self._cleanup:AddConnection(c)
	end

	self._cleanup:AddConnection(button.MouseButton1Click:Connect(function()
		self:_startListening()
	end))

	-- Global key listener so the keybind works even when UI doesn't have focus.
	self._cleanup:AddConnection(UserInputService.InputBegan:Connect(function(input, processed)
		self:_onInputBegan(input, processed)
	end))
	self._cleanup:AddConnection(UserInputService.InputEnded:Connect(function(input, processed)
		self:_onInputEnded(input, processed)
	end))

	self._cleanup:AddConnection(Theme.changed():Connect(function(newTheme)
		self:_applyTheme(newTheme)
	end))

	self:_updateLabel()
	return self
end

function Keybind:_updateLabel()
	if self._listening then
		self._keyLabel.Text = "..."
		return
	end
	if self._key and self._key ~= Enum.KeyCode.Unknown then
		self._keyLabel.Text = Utilities.keyCodeName(self._key)
	else
		self._keyLabel.Text = "None"
	end
end

function Keybind:_startListening()
	if self._listening then
		return
	end
	self._listening = true
	self:_updateLabel()
	local theme = Theme.get()
	Animation.strokeColor(self._stroke, theme.Accent, 0.15)
end

function Keybind:_stopListening()
	self._listening = false
	self:_updateLabel()
	local theme = Theme.get()
	Animation.strokeColor(self._stroke, theme.Border, 0.15)
end

function Keybind:_onInputBegan(input, processed)
	if self._listening then
		if input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode == Enum.KeyCode.Escape then
				self._key = Enum.KeyCode.Unknown
			else
				self._key = input.KeyCode
			end
			self:_persist()
			self:_stopListening()
			if self._callback then
				task.spawn(self._callback, self._key)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.MouseButton2
			or input.UserInputType == Enum.UserInputType.MouseButton3 then
			self._key = input.UserInputType
			self:_persist()
			self:_stopListening()
			if self._callback then
				task.spawn(self._callback, self._key)
			end
		end
		return
	end

	-- Window toggle behavior
	if self._window and not processed and self:_matches(input) then
		if self._mode == "Toggle" then
			self._window:Toggle()
		elseif self._mode == "Hold" then
			self._window:SetVisible(true)
		end
	end
end

function Keybind:_onInputEnded(input, processed)
	if self._listening then
		return
	end
	if self._window and self._mode == "Hold" and self:_matches(input) then
		self._window:SetVisible(false)
	end
end

function Keybind:_matches(input)
	if not self._key then
		return false
	end
	if typeof(self._key) == "EnumItem" then
		if self._key.EnumType == Enum.KeyCode then
			return input.KeyCode == self._key
		elseif self._key.EnumType == Enum.UserInputType then
			return input.UserInputType == self._key
		end
	end
	return false
end

function Keybind:_persist()
	if self._config and self.SaveKey then
		local value = self._key
		if typeof(value) == "EnumItem" then
			value = value.Name
		end
		self._config:Set(self.SaveKey, value)
	end
end

function Keybind:_applyTheme(theme)
	self._label.TextColor3 = theme.Text
	self._label.Font = theme.Font
	self._button.BackgroundColor3 = theme.Element
	self._keyLabel.TextColor3 = theme.Text
	self._keyLabel.Font = theme.FontSemibold
	self._stroke.Color = self._listening and theme.Accent or theme.Border
end

function Keybind:Set(key)
	local found = Utilities.findEnumKeyCode(key)
	if found then
		self._key = found
	elseif typeof(key) == "EnumItem" then
		self._key = key
	else
		self._key = Enum.KeyCode.Unknown
	end
	self:_persist()
	self:_updateLabel()
end

function Keybind:Get()
	return self._key
end

function Keybind:Destroy()
	self._cleanup:Destroy()
end

return Keybind
