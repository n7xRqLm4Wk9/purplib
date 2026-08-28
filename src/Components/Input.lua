-- Components/Input.lua
-- Dark rounded text input with a subtle border that turns purple on focus.


local Utilities = require("Core/Utilities")
local Theme = require("Core/Theme")
local Animation = require("Core/Animation")
local Common = require("Components/Common")

local Input = {}
Input.__index = Input

local ROW_HEIGHT = 38

function Input.new(parent, options, layoutOrder, context)
	options = options or {}
	local self = setmetatable({}, Input)
	self._cleanup = Common.cleanup()
	self._config = context and context.config
	self.SaveKey = options.SaveKey
	self._callback = options.Callback
	self._placeholder = options.PlaceholderText or options.Placeholder or "Enter text..."
	self._value = options.CurrentValue or ""
	self._focused = false
	self._onFocusLost = nil

	if self._config and options.SaveKey and self._config:HasKey(options.SaveKey) then
		self._value = self._config:Get(options.SaveKey) or ""
	end

	local theme = Theme.get()

	local row, labelHolder, valueHolder = Common.row(parent, layoutOrder, ROW_HEIGHT)
	valueHolder.Size = UDim2.new(1, -150, 1, 0)
	valueHolder.AnchorPoint = Vector2.new(1, 0.5)
	valueHolder.Position = UDim2.new(1, 0, 0.5, 0)
	self._cleanup:AddInstance(row)
	self.Instance = row

	local label = Common.label(labelHolder, options.Name or "Input", theme)
	self._label = label

	local box = Utilities.create("Frame", {
		Name = "InputBox",
		BackgroundColor3 = theme.Element,
		Size = UDim2.new(1, 0, 1, 0),
		BorderSizePixel = 0,
		Parent = valueHolder,
	})
	Utilities.corner(8, box)
	local stroke = Utilities.stroke(theme.Border, 1, 0, box)
	self._box = box
	self._stroke = stroke

	local textBox = Utilities.create("TextBox", {
		Name = "TextBox",
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 13,
		TextColor3 = theme.Text,
		PlaceholderText = self._placeholder,
		PlaceholderColor3 = theme.MutedText,
		Text = self._value,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -20, 1, 0),
		Position = UDim2.fromOffset(10, 0),
		TextWrapped = false,
		Parent = box,
	})
	self._textBox = textBox

	local function applyFocus()
		local target = self._focused and theme.Accent or theme.Border
		Animation.strokeColor(stroke, target, 0.15)
	end

	self._cleanup:AddConnection(textBox.Focused:Connect(function()
		self._focused = true
		applyFocus()
	end))
	self._cleanup:AddConnection(textBox.FocusLost:Connect(function(enterPressed)
		self._focused = false
		applyFocus()
		self._value = textBox.Text
		if self._config and self.SaveKey then
			self._config:Set(self.SaveKey, self._value)
		end
		if self._callback then
			task.spawn(self._callback, self._value, enterPressed)
		end
	end))

	self._cleanup:AddConnection(Theme.changed():Connect(function(newTheme)
		self:_applyTheme(newTheme)
	end))

	return self
end

function Input:_applyTheme(theme)
	self._label.TextColor3 = theme.Text
	self._label.Font = theme.Font
	self._box.BackgroundColor3 = theme.Element
	self._textBox.TextColor3 = theme.Text
	self._textBox.PlaceholderColor3 = theme.MutedText
	self._textBox.Font = theme.Font
	self._stroke.Color = self._focused and theme.Accent or theme.Border
end

function Input:Set(text)
	self._value = text or ""
	self._textBox.Text = self._value
	if self._config and self.SaveKey then
		self._config:Set(self.SaveKey, self._value)
	end
end

function Input:Get()
	return self._value
end

function Input:CaptureFocus()
	self._textBox:CaptureFocus()
end

function Input:Destroy()
	self._cleanup:Destroy()
end

return Input
