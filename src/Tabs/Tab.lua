-- Tabs/Tab.lua
-- A single content page: a scrolling frame with a large page title, optional
-- subtitle, and sections stacked below. The page itself is parented into the
-- content scroller only while it is active.

local Utilities = require("Core/Utilities")
local Theme = require("Core/Theme")
local Animation = require("Core/Animation")
local Common = require("Components/Common")
local Section = require("Tabs/Section")

local Tab = {}
Tab.__index = Tab

function Tab.new(parent, options, context)
	options = options or {}
	local self = setmetatable({}, Tab)
	self._cleanup = Common.cleanup()
	self._context = context or {}
	self._sections = {}
	self._visible = false

	local theme = Theme.get()

	-- The page root is the scrolling frame. It is sized to fill content area.
	local page = Utilities.create("ScrollingFrame", {
		Name = "PurpTab_" .. tostring(options.Name or "Tab"),
		BackgroundColor3 = theme.Content,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = parent,
	})
	Utilities.padding({ top = 28, bottom = 32, left = 32, right = 32 }, page)
	Utilities.corner(12, page)
	Utilities.stroke(theme.Border, 1, 0, page)
	self.Instance = page
	self._cleanup:AddInstance(page)

	-- Pretty scrollbar
	do
		local _, _, conns = Common.prettyScrollbar(page, theme, true)
		for _, c in ipairs(conns) do
			self._cleanup:AddConnection(c)
		end
	end

	Utilities.create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 20),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = page,
	})

	-- Header
	local header = Utilities.create("Frame", {
		Name = "Header",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 0,
		Parent = page,
	})
	self._header = header

	local title = Utilities.create("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Font = theme.FontSemibold,
		TextSize = 26,
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = options.Name or "Tab",
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		Parent = header,
	})
	self._title = title

	if options.Subtitle and options.Subtitle ~= "" then
		local subtitle = Utilities.create("TextLabel", {
			Name = "Subtitle",
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = 14,
			TextColor3 = theme.SecondaryText,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
			Position = UDim2.fromOffset(0, 32),
			Text = options.Subtitle,
			Parent = header,
		})
		self._subtitle = subtitle
	end

	self._sectionOrder = 1

	self._cleanup:AddConnection(Theme.changed():Connect(function(newTheme)
		self:_applyTheme(newTheme)
	end))

	return self
end

function Tab:CreateSection(title)
	local section = Section.new(self.Instance, title, self._sectionOrder, self._context)
	self._sectionOrder = self._sectionOrder + 1
	table.insert(self._sections, section)
	return section
end

function Tab:SetVisible(visible)
	self._visible = visible
	self.Instance.Visible = visible
	if visible then
		self.Instance.CanvasPosition = Vector2.new(0, 0)
		-- Subtle fade in of the surface. We tween BackgroundTransparency
		-- (GroupTransparency is CanvasGroup-only and would error here).
		local theme = Theme.get()
		self.Instance.BackgroundTransparency = 0.25
		Animation.tween(self.Instance, TweenInfo.new(0.2), {
			BackgroundTransparency = 0,
		})
	end
end

function Tab:_applyTheme(theme)
	self.Instance.BackgroundColor3 = theme.Content
	self._title.TextColor3 = theme.Text
	self._title.Font = theme.FontSemibold
	if self._subtitle then
		self._subtitle.TextColor3 = theme.SecondaryText
		self._subtitle.Font = theme.Font
	end
	local stroke = self.Instance:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = theme.Border
	end
end

function Tab:Destroy()
	for _, section in ipairs(self._sections) do
		if section.Destroy then
			section:Destroy()
		end
	end
	table.clear(self._sections)
	self._cleanup:Destroy()
end

return Tab
