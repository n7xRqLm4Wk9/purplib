-- Components/Label.lua
-- A simple one-line text label.

local Utilities = require("Core/Utilities")
local Theme = require("Core/Theme")
local Common = require("Components/Common")

local Label = {}
Label.__index = Label

function Label.new(parent, options, layoutOrder)
	options = options or {}
	local self = setmetatable({}, Label)
	self._cleanup = Common.cleanup()
	local theme = Theme.get()
	local text = options.Text or options.Name or "Label"
	local color = options.Color == "Secondary" and theme.SecondaryText
		or options.Color == "Muted" and theme.MutedText
		or (typeof(options.Color) == "Color3" and options.Color)
		or theme.Text

	local root = Utilities.create("TextLabel", {
		Name = "PurpLabel",
		BackgroundTransparency = 1,
		Font = options.Font or theme.Font,
		TextSize = options.TextSize or 14,
		TextColor3 = color,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = options.Wrapped ~= false,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		LayoutOrder = layoutOrder or 0,
		Text = text,
		Parent = parent,
	})
	self.Instance = root
	self._cleanup:AddInstance(root)

	self._cleanup:AddConnection(Theme.changed():Connect(function(newTheme)
		root.Font = newTheme.Font
		if typeof(options.Color) ~= "Color3" and not options.Color then
			root.TextColor3 = newTheme.Text
		end
	end))

	return self
end

function Label:Set(text)
	self.Instance.Text = text
end

function Label:Get()
	return self.Instance.Text
end

function Label:Destroy()
	self._cleanup:Destroy()
end

return Label
