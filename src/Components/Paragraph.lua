-- Components/Paragraph.lua
-- A titled paragraph block with comfortable line spacing.

local Utilities = require("Core/Utilities")
local Theme = require("Core/Theme")
local Common = require("Components/Common")

local Paragraph = {}
Paragraph.__index = Paragraph

function Paragraph.new(parent, options, layoutOrder)
	options = options or {}
	local self = setmetatable({}, Paragraph)
	self._cleanup = Common.cleanup()
	local theme = Theme.get()

	local root = Utilities.create("Frame", {
		Name = "PurpParagraph",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = layoutOrder or 0,
		Parent = parent,
	})
	self.Instance = root
	self._cleanup:AddInstance(root)

	local hasTitle = options.Title ~= nil and options.Title ~= ""
	if hasTitle then
		local title = Utilities.create("TextLabel", {
			Name = "Title",
			BackgroundTransparency = 1,
			Font = theme.FontSemibold,
			TextSize = 14,
			TextColor3 = theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
			Text = options.Title,
			Parent = root,
		})
		self._title = title
	end

	local body = Utilities.create("TextLabel", {
		Name = "Body",
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 13,
		TextColor3 = theme.SecondaryText,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		Position = hasTitle and UDim2.fromOffset(0, 22) or UDim2.new(),
		Text = options.Content or options.Text or "",
		Parent = root,
	})
	self._body = body

	self._cleanup:AddConnection(Theme.changed():Connect(function(newTheme)
		if self._title then
			self._title.Font = newTheme.FontSemibold
			self._title.TextColor3 = newTheme.Text
		end
		self._body.Font = newTheme.Font
		self._body.TextColor3 = newTheme.SecondaryText
	end))

	return self
end

function Paragraph:Set(title, content)
	if title and self._title then
		self._title.Text = title
	end
	if content then
		self._body.Text = content
	end
end

function Paragraph:SetTitle(title)
	if self._title then
		self._title.Text = title
	end
end

function Paragraph:SetContent(content)
	self._body.Text = content
end

function Paragraph:Destroy()
	self._cleanup:Destroy()
end

return Paragraph
