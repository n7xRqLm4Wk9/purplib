-- Window/Sidebar.lua
-- The left navigation panel. Renders tabs as icon + label rows with a purple
-- vertical accent bar for the active tab. The sidebar scrolls independently
-- when tabs overflow.

local Utilities = require("Core/Utilities")
local Theme = require("Core/Theme")
local Animation = require("Core/Animation")
local Icon = require("Core/Icon")
local Common = require("Components/Common")

local Sidebar = {}
Sidebar.__index = Sidebar

local ITEM_HEIGHT = 46
local ITEM_GAP = 4

function Sidebar.new(parent, context)
	local self = setmetatable({}, Sidebar)
	self._cleanup = Common.cleanup()
	self._context = context or {}
	self._tabs = {}
	self._activeTab = nil
	self._onSelect = nil

	local theme = Theme.get()

	local root = Utilities.create("Frame", {
		Name = "Sidebar",
		BackgroundColor3 = theme.Sidebar,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 270, 1, 0),
		Position = UDim2.fromOffset(0, 0),
		Parent = parent,
	})
	Utilities.corner(12, root)
	Utilities.stroke(theme.Border, 1, 0, root)
	Utilities.padding({ top = 14, bottom = 14, left = 12, right = 12 }, root)
	self.Instance = root
	self._cleanup:AddInstance(root)

	-- Header (Purp wordmark / section heading)
	local header = Utilities.create("Frame", {
		Name = "SidebarHeader",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 36),
		LayoutOrder = 0,
		Parent = root,
	})
	local headerTitle = Utilities.create("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Font = theme.FontBold,
		TextSize = 12,
		TextColor3 = theme.MutedText,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "MENU",
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.fromOffset(4, 0),
		Parent = header,
	})
	self._header = header

	local list = Utilities.create("ScrollingFrame", {
		Name = "TabList",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, -44),
		Position = UDim2.fromOffset(0, 44),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = root,
	})
	Utilities.create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, ITEM_GAP),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = list,
	})
	self._list = list

	do
		local _, _, conns = Common.prettyScrollbar(list, theme, true)
		for _, c in ipairs(conns) do
			self._cleanup:AddConnection(c)
		end
	end

	self._cleanup:AddConnection(Theme.changed():Connect(function(newTheme)
		self:_applyTheme(newTheme)
	end))

	return self
end

function Sidebar:OnSelect(callback)
	self._onSelect = callback
end

-- Compact mode: hide text labels and collapse the rail to an icon-only column.
-- Used on narrow/mobile screens.
function Sidebar:SetCompact(compact)
	self._compact = compact
	self._header.Visible = not compact
	self._list.Position = compact and UDim2.fromOffset(0, 14) or UDim2.fromOffset(0, 44)
	for _, entry in ipairs(self._tabs) do
		entry.label.Visible = not compact
		if compact then
			entry.icon.Position = UDim2.fromScale(0.5, 0.5)
			entry.icon.AnchorPoint = Vector2.new(0.5, 0.5)
			-- Center the accent bar too
			entry.accent.Position = UDim2.new(0, 0, 0.5, 0)
		else
			entry.icon.Position = UDim2.new(0, 14, 0.5, 0)
			entry.icon.AnchorPoint = Vector2.new(0, 0.5)
			entry.accent.Position = UDim2.new(0, 4, 0.5, 0)
		end
	end
end

function Sidebar:_applyTheme(theme)
	self.Instance.BackgroundColor3 = theme.Sidebar
	for _, entry in ipairs(self._tabs) do
		entry.button.BackgroundColor3 = entry.active and theme.ActiveItem
			or Color3.fromRGB(0, 0, 0)
		entry.button.BackgroundTransparency = entry.active and 0 or 1
		entry.accent.BackgroundColor3 = theme.Accent
		Icon.render(entry.icon, entry.iconName, entry.active and theme.Text or theme.SecondaryText, 19)
		entry.label.TextColor3 = entry.active and theme.Text or theme.SecondaryText
		entry.label.Font = entry.active and theme.FontSemibold or theme.Font
	end
end

function Sidebar:AddTab(tab)
	local theme = Theme.get()
	local index = #self._tabs + 1

	local item = Utilities.create("TextButton", {
		Name = "Tab_" .. tab.name,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, ITEM_HEIGHT),
		LayoutOrder = index,
		Text = "",
		ClipsDescendants = true,
		Parent = self._list,
	})
	Utilities.corner(9, item)

	-- Purple accent bar on the far left
	local accent = Utilities.create("Frame", {
		Name = "Accent",
		BackgroundColor3 = theme.Accent,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(3, 0),
		Parent = item,
	})
	Utilities.corner(2, accent)

	local iconHolder = Utilities.create("Frame", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 14, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(20, 20),
		Parent = item,
	})
	Icon.render(iconHolder, tab.icon, theme.SecondaryText, 19)

	local label = Utilities.create("TextLabel", {
		Name = "Label",
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 14,
		TextColor3 = theme.SecondaryText,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = tab.name,
		Size = UDim2.new(1, -52, 1, 0),
		Position = UDim2.fromOffset(44, 0),
		Parent = item,
	})

	local entry = {
		tab = tab,
		button = item,
		accent = accent,
		icon = iconHolder,
		iconName = tab.icon,
		label = label,
		active = false,
	}
	table.insert(self._tabs, entry)

	local cleanup = self._cleanup
	-- Hover. The normal color is transparent (inactive) or the active-item
	-- tint; hover lightens inactive rows but leaves active rows alone.
	for _, c in ipairs(Common.hover(item, {
		Object = item,
		Normal = function()
			if entry.active then
				return Theme.get().ActiveItem
			end
			return Color3.fromRGB(0, 0, 0)
		end,
		Hover = function()
			if entry.active then
				return Theme.get().ActiveItem
			end
			return Theme.get().Element
		end,
	})) do
		cleanup:AddConnection(c)
	end

	-- Keep transparency in sync with the active state so the Normal color
	-- (which may be transparent black) actually shows through.
	entry.button.BackgroundTransparency = 0
	entry.button.BackgroundColor3 = entry.active and theme.ActiveItem
		or Color3.fromRGB(0, 0, 0)
	entry.button.BackgroundTransparency = entry.active and 0 or 1

	cleanup:AddConnection(item.MouseButton1Click:Connect(function()
		if self._onSelect then
			self._onSelect(tab)
		end
	end))

	-- Start accent hidden
	accent.Size = UDim2.fromOffset(3, 0)

	return entry
end

function Sidebar:SetActive(tab)
	local theme = Theme.get()
	for _, entry in ipairs(self._tabs) do
		local isActive = entry.tab == tab
		entry.active = isActive
		if isActive then
			Animation.color(entry.button, theme.ActiveItem, 0.15)
			entry.button.BackgroundTransparency = 0
			Animation.tween(entry.accent, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(3, 20),
			})
			Icon.render(entry.icon, entry.iconName, theme.Text, 19)
			entry.label.TextColor3 = theme.Text
			entry.label.Font = theme.FontSemibold
		else
			Animation.color(entry.button, Color3.fromRGB(0, 0, 0), 0.15)
			entry.button.BackgroundTransparency = 1
			Animation.tween(entry.accent, TweenInfo.new(0.12), {
				Size = UDim2.fromOffset(3, 0),
			})
			Icon.render(entry.icon, entry.iconName, theme.SecondaryText, 19)
			entry.label.TextColor3 = theme.SecondaryText
			entry.label.Font = theme.Font
		end
	end
	self._activeTab = tab
end

function Sidebar:Destroy()
	self._cleanup:Destroy()
end

return Sidebar
