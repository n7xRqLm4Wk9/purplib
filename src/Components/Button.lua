-- Components/Button.lua
-- Rounded dark button with a subtle purple hover. Fires Callback on click.

local Utilities = require("Core/Utilities")
local Theme = require("Core/Theme")
local Animation = require("Core/Animation")
local Icon = require("Core/Icon")
local Common = require("Components/Common")

local Button = {}
Button.__index = Button

function Button.new(parent, options, layoutOrder, config)
	options = options or {}
	local self = setmetatable({}, Button)
	self._cleanup = Common.cleanup()
	self._callback = options.Callback
	self._config = config

	local theme = Theme.get()

	local root = Utilities.create("TextButton", {
		Name = "PurpButton",
		BackgroundColor3 = theme.Element,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, options.Height or 42),
		LayoutOrder = layoutOrder or 0,
		Text = "",
		Parent = parent,
	})
	Utilities.corner(10, root)
	self.Instance = root
	self._cleanup:AddInstance(root)

	local label = Utilities.create("TextLabel", {
		Name = "Text",
		BackgroundTransparency = 1,
		Font = theme.FontSemibold,
		TextSize = 14,
		TextColor3 = theme.Text,
		Text = options.Name or "Button",
		Size = UDim2.new(1, -32, 1, 0),
		Position = UDim2.fromOffset(16, 0),
		TextXAlignment = options.Icon and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
		Parent = root,
	})
	self._label = label

	local iconHolder
	if options.Icon then
		iconHolder = Utilities.create("Frame", {
			Name = "Icon",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 14, 0.5, 0),
			Size = UDim2.fromOffset(18, 18),
			Parent = root,
		})
		Icon.render(iconHolder, options.Icon, theme.Text, 18)
		self._iconHolder = iconHolder
		label.Position = UDim2.fromOffset(40, 0)
		label.Size = UDim2.new(1, -52, 1, 0)
	end

	-- Hover behavior
	for _, connection in ipairs(Common.hover(root, {
		Object = root,
		Normal = theme.Element,
		Hover = theme.ElementHover,
		Pressed = theme.ElementPressed,
	})) do
		self._cleanup:AddConnection(connection)
	end

	self._cleanup:AddConnection(root.MouseButton1Click:Connect(function()
		if self._callback then
			task.spawn(self._callback)
		end
	end))

	self._cleanup:AddConnection(Theme.changed():Connect(function(newTheme)
		self:_applyTheme(newTheme)
	end))

	return self
end

function Button:_applyTheme(theme)
	self.Instance.BackgroundColor3 = theme.Element
	self._label.TextColor3 = theme.Text
	self._label.Font = theme.FontSemibold
	if self._iconHolder then
		local iconName = self._iconHolder:GetAttribute("IconName")
		if iconName then
			Icon.render(self._iconHolder, iconName, theme.Text, 18)
		end
	end
end

function Button:SetText(text)
	self._label.Text = text
end

function Button:SetCallback(callback)
	self._callback = callback
end

function Button:Click()
	if self._callback then
		task.spawn(self._callback)
	end
end

function Button:Destroy()
	self._cleanup:Destroy()
end

return Button
