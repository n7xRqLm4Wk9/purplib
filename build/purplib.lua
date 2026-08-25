--[[
    Purp - Modern Roblox UI Library
    Build: 2026-08-25 17:24 UTC
    Modules: 21

    Loadstring / direct-load build. Returns the Purp table.
        local Purp = loadstring(game:HttpGet(
            "https://raw.githubusercontent.com/n7xRqLm4Wk9/purplib/arena/01a03983-purplib/build/purplib.lua"
        ))()

    Source & documentation: https://github.com/n7xRqLm4Wk9/purplib
--]]

return (function()
local __PURP_MODULES = {}
local __PURP_CACHE = {}
local function __purp_require(name)
    local cached = __PURP_CACHE[name]
    if cached ~= nil then
        return cached
    end
    local factory = __PURP_MODULES[name]
    if factory == nil then
        error("Purp: module not found: " .. tostring(name), 2)
    end
    local result = factory(__purp_require)
    __PURP_CACHE[name] = result
    return result
end
__PURP_MODULES["Components/Button"] = function(__purp_require)
-- Components/Button.lua
-- Rounded dark button with a subtle purple hover. Fires Callback on click.

local Utilities = __purp_require("Core/Utilities")
local Theme = __purp_require("Core/Theme")
local Animation = __purp_require("Core/Animation")
local Icon = __purp_require("Core/Icon")
local Common = __purp_require("Components/Common")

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

end
__PURP_MODULES["Components/Common"] = function(__purp_require)
-- Components/Common.lua
-- Shared building blocks used by multiple components: themed hover behavior,
-- custom subtle scrollbars, row frames, and cleanup tracking.

local Utilities = __purp_require("Core/Utilities")
local Theme = __purp_require("Core/Theme")
local Animation = __purp_require("Core/Animation")

local Common = {}

-- Attach hover behavior to a button-like frame. Calls onEnter/onLeave and can
-- tween a background color automatically.
function Common.hover(button, options)
	options = options or {}
	local normalColor = options.Normal
	local hoverColor = options.Hover
	local pressColor = options.Pressed
	local connections = {}
	local hovering = false
	local pressing = false

	local function resolve(value)
		if type(value) == "function" then
			return value()
		end
		return value
	end

	local function apply()
		local target
		if pressing then
			target = resolve(pressColor)
		end
		if target == nil and hovering then
			target = resolve(hoverColor)
		end
		if target == nil then
			target = resolve(normalColor)
		end
		if target then
			if options.Object then
				Animation.color(options.Object, target, 0.12)
			elseif options.Stroke then
				Animation.strokeColor(options.Stroke, target, 0.12)
			end
		end
	end

	table.insert(connections, button.MouseEnter:Connect(function()
		hovering = true
		apply()
		if options.OnEnter then
			options.OnEnter()
		end
	end))
	table.insert(connections, button.MouseLeave:Connect(function()
		hovering = false
		pressing = false
		apply()
		if options.OnLeave then
			options.OnLeave()
		end
	end))
	if button:IsA("GuiButton") then
		table.insert(connections, button.MouseButton1Down:Connect(function()
			pressing = true
			apply()
		end))
		table.insert(connections, button.MouseButton1Up:Connect(function()
			pressing = false
			apply()
		end))
	end
	return connections
end

-- Convert a ScrollingFrame to use a custom subtle scrollbar. The default
-- scrollbar is hidden and replaced with two thin frames.
function Common.prettyScrollbar(scrollingFrame, theme, vertical)
	theme = theme or Theme.get()
	vertical = vertical ~= false

	scrollingFrame.ScrollBarThickness = 0
	scrollingFrame.ScrollBarImageTransparency = 1
	scrollingFrame.ScrollingEnabled = true
	scrollingFrame.BorderSizePixel = 0

	local track = Utilities.create("Frame", {
		Name = "ScrollTrack",
		BackgroundColor3 = theme.Border,
		BackgroundTransparency = 0.85,
		BorderSizePixel = 0,
		Visible = false,
		Parent = scrollingFrame,
	})
	local thumb = Utilities.create("Frame", {
		Name = "ScrollThumb",
		BackgroundColor3 = theme.SecondaryText,
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		Parent = track,
	})
	Utilities.corner(3, track)
	Utilities.corner(3, thumb)

	local function layout()
		local width = vertical and 4 or 4
		if vertical then
			track.AnchorPoint = Vector2.new(1, 0)
			track.Position = UDim2.new(1, -4, 0, 2)
			track.Size = UDim2.new(0, width, 1, -4)
		else
			track.AnchorPoint = Vector2.new(0, 1)
			track.Position = UDim2.new(0, 2, 1, -4)
			track.Size = UDim2.new(1, -4, 0, width)
		end
	end
	layout()

	local function update()
		local abs = scrollingFrame.AbsoluteSize
		local canvas = scrollingFrame.AbsoluteCanvasSize
		if vertical then
			local view = abs.Y
			local content = canvas.Y
			if content <= view + 1 then
				track.Visible = false
				return
			end
			track.Visible = true
			local ratio = math.clamp(view / content, 0.1, 1)
			thumb.Size = UDim2.new(1, 0, ratio, 0)
			local scroll = scrollingFrame.CanvasPosition.Y
			local maxScroll = math.max(0, content - view)
			local t = maxScroll > 0 and (scroll / maxScroll) or 0
			thumb.Position = UDim2.new(0, 0, t * (1 - ratio), 0)
		else
			local view = abs.X
			local content = canvas.X
			if content <= view + 1 then
				track.Visible = false
				return
			end
			track.Visible = true
			local ratio = math.clamp(view / content, 0.1, 1)
			thumb.Size = UDim2.new(ratio, 0, 1, 0)
			local scroll = scrollingFrame.CanvasPosition.X
			local maxScroll = math.max(0, content - view)
			local t = maxScroll > 0 and (scroll / maxScroll) or 0
			thumb.Position = UDim2.new(t * (1 - ratio), 0, 0, 0)
		end
	end

	local connections = {}
	table.insert(connections, scrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(update))
	table.insert(connections, scrollingFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(update))
	table.insert(connections, scrollingFrame:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(update))
	table.insert(connections, Theme.changed():Connect(function(newTheme)
		track.BackgroundColor3 = newTheme.Border
		thumb.BackgroundColor3 = newTheme.SecondaryText
	end))
	update()
	return track, thumb, connections
end

-- Build a standard "row" container used by Toggle/Slider/Dropdown/Keybind.
-- The row holds a left-aligned label and an optional right-aligned value area.
function Common.row(parent, layoutOrder, height)
	local row = Utilities.create("Frame", {
		Name = "ControlRow",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, height or 38),
		LayoutOrder = layoutOrder,
		Parent = parent,
	})
	local labelHolder = Utilities.create("Frame", {
		Name = "LabelHolder",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -140, 1, 0),
		Position = UDim2.fromOffset(0, 0),
		Parent = row,
	})
	local valueHolder = Utilities.create("Frame", {
		Name = "ValueHolder",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(130, 32),
		Parent = row,
	})
	return row, labelHolder, valueHolder
end

-- Standard text label used on the left of a control row.
function Common.label(parent, text, theme)
	theme = theme or Theme.get()
	return Utilities.create("TextLabel", {
		Name = "Label",
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 14,
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = text,
		Size = UDim2.new(1, 0, 1, 0),
		Parent = parent,
	})
end

-- Cleanup helper: collect connections, tweens and instances then tear them
-- down in one call. Returns an object with Add/Destroy.
function Common.cleanup()
	local object = {
		connections = {},
		instances = {},
		maid = nil,
	}
	function object:AddConnection(connection)
		table.insert(self.connections, connection)
	end
	function object:AddInstance(instance)
		table.insert(self.instances, instance)
	end
	function object:Destroy()
		Utilities.disconnectAll(self.connections)
		for _, instance in ipairs(self.instances) do
			if instance and instance.Parent then
				pcall(function()
					Animation.stopAll(instance)
				end)
				instance:Destroy()
			end
		end
		table.clear(self.instances)
	end
	return object
end

return Common

end
__PURP_MODULES["Components/Dropdown"] = function(__purp_require)
-- Components/Dropdown.lua
-- Rounded dark selector that opens a floating popup list. The popup is parented
-- to a shared top-level overlay (passed via context.overlay) so it is never
-- clipped by the window's CanvasGroup.


local Utilities = __purp_require("Core/Utilities")
local Theme = __purp_require("Core/Theme")
local Animation = __purp_require("Core/Animation")
local Icon = __purp_require("Core/Icon")
local Common = __purp_require("Components/Common")

local Dropdown = {}
Dropdown.__index = Dropdown

local ROW_HEIGHT = 38
local ITEM_HEIGHT = 36
local MAX_VISIBLE_ITEMS = 6

function Dropdown.new(parent, options, layoutOrder, context)
	options = options or {}
	local self = setmetatable({}, Dropdown)
	self._cleanup = Common.cleanup()
	self._config = context and context.config
	self._overlay = context and context.overlay
	self.SaveKey = options.SaveKey
	self._options = options.Options or {}
	self._multiple = options.Multiple == true
	self._callback = options.Callback
	self._open = false

	if self._multiple then
		self._value = {}
		if options.CurrentValue and type(options.CurrentValue) == "table" then
			for _, v in ipairs(options.CurrentValue) do
				self._value[v] = true
			end
		end
	else
		self._value = options.CurrentValue or self._options[1]
	end

	-- Restore from config
	if self._config and options.SaveKey and self._config:HasKey(options.SaveKey) then
		local saved = self._config:Get(options.SaveKey)
		if self._multiple and type(saved) == "table" then
			self._value = saved
		elseif not self._multiple then
			self._value = saved
		end
	end

	local theme = Theme.get()

	local row, labelHolder, valueHolder = Common.row(parent, layoutOrder, ROW_HEIGHT)
	valueHolder.Size = UDim2.new(1, -150, 0, ROW_HEIGHT)
	valueHolder.AnchorPoint = Vector2.new(1, 0.5)
	valueHolder.Position = UDim2.new(1, 0, 0.5, 0)
	self._cleanup:AddInstance(row)
	self.Instance = row

	local label = Common.label(labelHolder, options.Name or "Dropdown", theme)
	self._label = label

	local selector = Utilities.create("TextButton", {
		Name = "Selector",
		BackgroundColor3 = theme.Element,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		Text = "",
		Parent = valueHolder,
	})
	Utilities.corner(8, selector)
	local stroke = Utilities.stroke(theme.Border, 1, 0, selector)
	self._selector = selector
	self._stroke = stroke

	local valueText = Utilities.create("TextLabel", {
		Name = "Value",
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 13,
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Size = UDim2.new(1, -40, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		Text = "",
		Parent = selector,
	})
	self._valueText = valueText

	local chevron = Utilities.create("Frame", {
		Name = "Chevron",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		Parent = selector,
	})
	self._chevron = chevron

	for _, c in ipairs(Common.hover(selector, {
		Object = selector,
		Normal = theme.Element,
		Hover = theme.ElementHover,
	})) do
		self._cleanup:AddConnection(c)
	end

	self._cleanup:AddConnection(selector.MouseButton1Click:Connect(function()
		self:Toggle()
	end))

	self._cleanup:AddConnection(Theme.changed():Connect(function(newTheme)
		self:_applyTheme(newTheme)
	end))

	self:_updateValueText()
	Icon.render(chevron, "chevron-down", theme.SecondaryText, 16)

	return self
end

function Dropdown:_updateValueText()
	if self._multiple then
		local count = 0
		for _ in pairs(self._value) do
			count = count + 1
		end
		if count == 0 then
			self._valueText.Text = "None"
		elseif count == 1 then
			for k in pairs(self._value) do
				self._valueText.Text = tostring(k)
			end
		else
			self._valueText.Text = count .. " selected"
		end
	else
		self._valueText.Text = self._value ~= nil and tostring(self._value) or "Select..."
	end
end

function Dropdown:_ensurePopup()
	if self._popup then
		return self._popup
	end
	local theme = Theme.get()
	local overlay = self._overlay
	if not overlay then
		return nil
	end

	local popup = Utilities.create("Frame", {
		Name = "PurpDropdownPopup",
		BackgroundColor3 = theme.Card,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(200, 0),
		AutomaticSize = Enum.AutomaticSize.None,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 50,
		Parent = overlay,
	})
	Utilities.corner(10, popup)
	Utilities.stroke(theme.Border, 1, 0, popup)
	self._popup = popup

	local list = Utilities.create("ScrollingFrame", {
		Name = "List",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = 51,
		Parent = popup,
	})
	Utilities.padding(6, list)
	Utilities.create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 2),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = list,
	})
	self._list = list

	-- Click catcher (closes when clicking outside)
	local catcher = Utilities.create("TextButton", {
		Name = "Catcher",
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 49,
		Visible = false,
		Parent = overlay,
	})
	self._catcher = catcher
	self._cleanup:AddConnection(catcher.MouseButton1Click:Connect(function()
		self:Close()
	end))

	self:_renderItems()
	return popup
end

function Dropdown:_renderItems()
	if not self._list then
		return
	end
	for _, child in ipairs(self._list:GetChildren()) do
		if child:IsA("GuiButton") or child.Name == "Item" then
			child:Destroy()
		end
	end
	local theme = Theme.get()
	for index, option in ipairs(self._options) do
		local isSelected
		if self._multiple then
			isSelected = self._value[option] == true
		else
			isSelected = option == self._value
		end
		local item = Utilities.create("TextButton", {
			Name = "Item",
			BackgroundColor3 = isSelected and theme.ActiveItem or Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = isSelected and 0 or 1,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, ITEM_HEIGHT),
			LayoutOrder = index,
			Text = "",
			ZIndex = 52,
			Parent = self._list,
		})
		Utilities.corner(6, item)
		local itemLabel = Utilities.create("TextLabel", {
			Name = "Text",
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = 13,
			TextColor3 = isSelected and theme.Text or theme.SecondaryText,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			Size = UDim2.new(1, -30, 1, 0),
			Position = UDim2.fromOffset(10, 0),
			Text = tostring(option),
			ZIndex = 53,
			Parent = item,
		})
		local checkHolder
		if isSelected then
			checkHolder = Utilities.create("Frame", {
				Name = "Check",
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = UDim2.fromOffset(16, 16),
				ZIndex = 53,
				Parent = item,
			})
			Icon.render(checkHolder, "check", theme.Accent, 16)
		end

		for _, c in ipairs(Common.hover(item, {
			Object = item,
			Normal = isSelected and theme.ActiveItem or Color3.fromRGB(0, 0, 0),
			Hover = theme.ElementHover,
		})) do
			self._cleanup:AddConnection(c)
		end

		self._cleanup:AddConnection(item.MouseButton1Click:Connect(function()
			self:_select(option)
		end))
	end
end

function Dropdown:_select(option)
	if self._multiple then
		self._value[option] = not self._value[option]
		if self._config and self.SaveKey then
			self._config:Set(self.SaveKey, self._value)
		end
		if self._callback then
			task.spawn(self._callback, self._value)
		end
		self:_renderItems()
	else
		self._value = option
		if self._config and self.SaveKey then
			self._config:Set(self.SaveKey, option)
		end
		if self._callback then
			task.spawn(self._callback, option)
		end
		self:_updateValueText()
		self:_renderItems()
		self:Close()
	end
	self:_updateValueText()
end

function Dropdown:_positionPopup()
	if not self._popup then
		return
	end
	local selectorPos = self._selector.AbsolutePosition
	local selectorSize = self._selector.AbsoluteSize
	local itemCount = #self._options
	local visibleItems = math.min(itemCount, MAX_VISIBLE_ITEMS)
	local popupHeight = visibleItems * ITEM_HEIGHT + 12 + (itemCount > MAX_VISIBLE_ITEMS and 8 or 0)
	local popupWidth = math.max(selectorSize.X, 200)

	self._popup.Size = UDim2.fromOffset(popupWidth, popupHeight)

	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
		or Vector2.new(1920, 1080)
	local belowSpace = viewport.Y - (selectorPos.Y + selectorSize.Y + 8)
	local openBelow = belowSpace >= popupHeight or belowSpace > selectorPos.Y

	if openBelow then
		self._popup.AnchorPoint = Vector2.new(0, 0)
		self._popup.Position = UDim2.fromOffset(selectorPos.X, selectorPos.Y + selectorSize.Y + 6)
	else
		self._popup.AnchorPoint = Vector2.new(0, 1)
		self._popup.Position = UDim2.fromOffset(selectorPos.X, selectorPos.Y - 6)
	end
end

function Dropdown:_computeMetrics()
	local selectorSize = self._selector.AbsoluteSize
	local itemCount = math.max(1, #self._options)
	local visibleItems = math.min(itemCount, MAX_VISIBLE_ITEMS)
	local width = math.max(selectorSize.X, 200)
	local height = visibleItems * ITEM_HEIGHT + 12
	return width, height
end

function Dropdown:Open()
	if self._open then
		return
	end
	local popup = self:_ensurePopup()
	if not popup then
		return
	end
	self._open = true
	self:_renderItems()

	local width, height = self:_computeMetrics()
	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
		or Vector2.new(1920, 1080)
	local selectorPos = self._selector.AbsolutePosition
	local selectorSize = self._selector.AbsoluteSize
	local belowSpace = viewport.Y - (selectorPos.Y + selectorSize.Y + 8)
	local openBelow = belowSpace >= height or belowSpace > selectorPos.Y

	if openBelow then
		popup.AnchorPoint = Vector2.new(0, 0)
		popup.Position = UDim2.fromOffset(selectorPos.X, selectorPos.Y + selectorSize.Y + 6)
	else
		popup.AnchorPoint = Vector2.new(0, 1)
		popup.Position = UDim2.fromOffset(selectorPos.X, selectorPos.Y - 6)
	end

	-- Start collapsed and invisible, then animate. AbsoluteSize is unreliable
	-- while Visible=false, so drive everything from computed offsets.
	popup.Size = UDim2.fromOffset(width, 0)
	popup.GroupTransparency = 1
	popup.Visible = true
	if self._catcher then
		self._catcher.Visible = true
	end

	Animation.tween(popup, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(width, height),
		GroupTransparency = 0,
	})
	Animation.tween(self._chevron, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
		Rotation = 180,
	})
end

function Dropdown:Close()
	if not self._open or not self._popup then
		return
	end
	self._open = false
	local popup = self._popup
	local width = math.max(self._selector.AbsoluteSize.X, 200)
	Animation.tween(popup, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
		GroupTransparency = 1,
		Size = UDim2.fromOffset(width, 0),
	})
	if self._catcher then
		self._catcher.Visible = false
	end
	Animation.tween(self._chevron, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
		Rotation = 0,
	})
	task.delay(0.14, function()
		if popup and popup.Parent then
			popup.Visible = false
		end
	end)
end

function Dropdown:Toggle()
	if self._open then
		self:Close()
	else
		self:Open()
	end
end

function Dropdown:_applyTheme(theme)
	self._label.TextColor3 = theme.Text
	self._label.Font = theme.Font
	self._selector.BackgroundColor3 = theme.Element
	self._stroke.Color = theme.Border
	self._valueText.TextColor3 = theme.Text
	self._valueText.Font = theme.Font
	if self._popup then
		self._popup.BackgroundColor3 = theme.Card
		local popupStroke = self._popup:FindFirstChildOfClass("UIStroke")
		if popupStroke then
			popupStroke.Color = theme.Border
		end
		self:_renderItems()
	end
	Icon.render(self._chevron, "chevron-down", theme.SecondaryText, 16)
end

function Dropdown:Set(value)
	if self._multiple and type(value) == "table" then
		self._value = {}
		for _, v in ipairs(value) do
			self._value[v] = true
		end
	else
		self._value = value
	end
	self:_updateValueText()
	self:_renderItems()
	if self._config and self.SaveKey then
		self._config:Set(self.SaveKey, self._value)
	end
	if self._callback then
		task.spawn(self._callback, self._value)
	end
end

function Dropdown:Get()
	return self._value
end

function Dropdown:Destroy()
	self:Close()
	self._cleanup:Destroy()
	if self._popup then
		self._popup:Destroy()
	end
end

return Dropdown

end
__PURP_MODULES["Components/Input"] = function(__purp_require)
-- Components/Input.lua
-- Dark rounded text input with a subtle border that turns purple on focus.


local Utilities = __purp_require("Core/Utilities")
local Theme = __purp_require("Core/Theme")
local Animation = __purp_require("Core/Animation")
local Common = __purp_require("Components/Common")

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

end
__PURP_MODULES["Components/Keybind"] = function(__purp_require)
-- Components/Keybind.lua
-- Shows the current bound key and lets the user click then press a key to
-- rebind. Supports mouse buttons and standard KeyCodes. Can optionally toggle
-- the parent window when the key is pressed globally.

local UserInputService = game:GetService("UserInputService")

local Utilities = __purp_require("Core/Utilities")
local Theme = __purp_require("Core/Theme")
local Animation = __purp_require("Core/Animation")
local Common = __purp_require("Components/Common")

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

end
__PURP_MODULES["Components/Label"] = function(__purp_require)
-- Components/Label.lua
-- A simple one-line text label.

local Utilities = __purp_require("Core/Utilities")
local Theme = __purp_require("Core/Theme")
local Common = __purp_require("Components/Common")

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

end
__PURP_MODULES["Components/Paragraph"] = function(__purp_require)
-- Components/Paragraph.lua
-- A titled paragraph block with comfortable line spacing.

local Utilities = __purp_require("Core/Utilities")
local Theme = __purp_require("Core/Theme")
local Common = __purp_require("Components/Common")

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

end
__PURP_MODULES["Components/Slider"] = function(__purp_require)
-- Components/Slider.lua
-- Thin rounded track with an accent-colored filled portion, circular knob and
-- a value readout. Supports click-to-position and drag, with optional integer
-- or decimal increments and suffix.

local UserInputService = game:GetService("UserInputService")

local Utilities = __purp_require("Core/Utilities")
local Theme = __purp_require("Core/Theme")
local Animation = __purp_require("Core/Animation")
local Common = __purp_require("Components/Common")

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

end
__PURP_MODULES["Components/Toggle"] = function(__purp_require)
-- Components/Toggle.lua
-- Modern pill switch. The entire row is clickable. Uses the accent color when
-- enabled and animates the knob between positions.

local Utilities = __purp_require("Core/Utilities")
local Theme = __purp_require("Core/Theme")
local Animation = __purp_require("Core/Animation")
local Common = __purp_require("Components/Common")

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

end
__PURP_MODULES["Core/Animation"] = function(__purp_require)
-- Core/Animation.lua
-- Centralized tween helper. Caches active tweens per object/property so
-- re-triggering a hover while a previous tween is still running does not
-- produce janky fighting. Cleans up when objects are destroyed.

local TweenService = game:GetService("TweenService")

local Animation = {}

-- Tracks active tween info so we can cancel overlapping animations.
-- Map: Instance -> { property -> {tween=, connection=} }
local active = setmetatable({}, { __mode = "k" })

local EASINGS = {
	Default = Enum.EasingStyle.Quad,
	Quad = Enum.EasingStyle.Quad,
	Linear = Enum.EasingStyle.Linear,
	Sine = Enum.EasingStyle.Sine,
	Back = Enum.EasingStyle.Back,
	Cubic = Enum.EasingStyle.Cubic,
	Quart = Enum.EasingStyle.Quart,
	Quint = Enum.EasingStyle.Quint,
	Expo = Enum.EasingStyle.Expo,
}

local function normalizeInfo(info)
	if typeof(info) == "TweenInfo" then
		return info
	end
	if type(info) == "number" then
		return TweenInfo.new(info, Enum.EasingStyle.Quad)
	end
	if type(info) == "table" then
		local style = info.Style or "Quad"
		if type(style) == "string" then
			style = EASINGS[style] or Enum.EasingStyle.Quad
		end
		return TweenInfo.new(
			info.Time or 0.15,
			style,
			info.Direction or Enum.EasingDirection.Out,
			info.RepeatCount or 0,
			info.Reverses or false,
			info.DelayTime or 0
		)
	end
	return TweenInfo.new(0.15, Enum.EasingStyle.Quad)
end

-- Cancel any running tween that touches the same property on the object.
local function cancelActive(object, properties)
	local tracked = active[object]
	if not tracked then
		return
	end
	for prop in pairs(properties) do
		local entry = tracked[prop]
		if entry then
			if entry.connection then
				entry.connection:Disconnect()
				entry.connection = nil
			end
			if entry.tween then
				entry.tween:Cancel()
				entry.tween:Destroy()
			end
			tracked[prop] = nil
		end
	end
end

-- Tween a single instance. Returns the Tween so callers can await it.
function Animation.tween(object, info, properties)
	local tweenInfo = normalizeInfo(info)
	if not active[object] then
		active[object] = {}
	end
	cancelActive(object, properties)

	local tween = TweenService:Create(object, tweenInfo, properties)
	local entries = active[object]
	local entry = { tween = tween }

	for prop in pairs(properties) do
		entries[prop] = entry
	end

	entry.connection = tween.Completed:Connect(function()
		if entry.connection then
			entry.connection:Disconnect()
			entry.connection = nil
		end
		for prop in pairs(properties) do
			if entries[prop] == entry then
				entries[prop] = nil
			end
		end
		tween:Destroy()
	end)

	tween:Play()
	return tween
end

-- Tween immediately without caching. Use for one-off sequences.
function Animation.tweenOnce(object, info, properties)
	local tween = TweenService:Create(object, normalizeInfo(info), properties)
	tween:Play()
	task.delay(normalizeInfo(info).Time + 0.1, function()
		tween:Destroy()
	end)
	return tween
end

-- Awaited tween helper: returns a Promise-like that resolves on completion.
function Animation.tweenAsync(object, info, properties)
	local tween = Animation.tween(object, info, properties)
	local thread = coroutine.running()
	local connection
	connection = tween.Completed:Connect(function(playbackState)
		connection:Disconnect()
		task.spawn(thread, playbackState)
	end)
	return coroutine.yield()
end

-- Convenience: tween BackgroundColor3 with default timing.
function Animation.color(object, targetColor, time)
	return Animation.tween(object, TweenInfo.new(time or 0.15, Enum.EasingStyle.Quad), {
		BackgroundColor3 = targetColor,
	})
end

-- Convenience: tween a UIStroke color.
function Animation.strokeColor(stroke, targetColor, time)
	return Animation.tween(stroke, TweenInfo.new(time or 0.15, Enum.EasingStyle.Quad), {
		Color = targetColor,
	})
end

-- Sequence of tweens, executed one after another. Each item is
-- { object, info, properties }.
function Animation.sequence(steps)
	task.spawn(function()
		for _, step in ipairs(steps) do
			local tween = Animation.tween(step[1], step[2], step[3])
			tween.Completed:Wait()
		end
	end)
end

-- Run tweens in parallel; returns a function to wait for all of them.
function Animation.parallel(tweens)
	local count = #tweens
	local remaining = count
	local bindable = Instance.new("BindableEvent")
	for _, entry in ipairs(tweens) do
		local tween = Animation.tween(entry[1], entry[2], entry[3])
		tween.Completed:Connect(function()
			remaining = remaining - 1
			if remaining == 0 then
				bindable:Fire()
			end
		end)
	end
	return function()
		if remaining > 0 then
			bindable.Event:Wait()
		end
		bindable:Destroy()
	end
end

-- Stop every active tween tied to an object (used on destroy).
function Animation.stopAll(object)
	local tracked = active[object]
	if not tracked then
		return
	end
	for _, entry in pairs(tracked) do
		if entry.connection then
			entry.connection:Disconnect()
		end
		if entry.tween then
			entry.tween:Cancel()
			entry.tween:Destroy()
		end
	end
	active[object] = nil
end

function Animation.cancel(object, prop)
	local tracked = active[object]
	if not tracked then
		return
	end
	if prop then
		local entry = tracked[prop]
		if entry then
			if entry.connection then
				entry.connection:Disconnect()
			end
			if entry.tween then
				entry.tween:Cancel()
				entry.tween:Destroy()
			end
			tracked[prop] = nil
		end
	else
		Animation.stopAll(object)
	end
end

-- Standard timing presets so components share the same feel.
Animation.Timings = {
	Fast = 0.1,
	Default = 0.16,
	Slow = 0.25,
	Page = 0.2,
	Popup = 0.18,
}

return Animation

end
__PURP_MODULES["Core/Configuration"] = function(__purp_require)
-- Core/Configuration.lua
-- Optional persistence layer. When a ConfigurationSaving config is supplied to
-- Purp:CreateWindow, component values are stored in memory and (when the
-- executor supports readfile/writefile/isfile) persisted as JSON under the
-- configured file name. Components call Configuration:Set / :Get with a
-- unique key; the table is written on every change (debounced).

local Utilities = __purp_require("Core/Utilities")

local Configuration = {}
Configuration.__index = Configuration

-- Executor globals (writefile/readfile/...) are injected into the global
-- environment. We look them up defensively because getfenv is not available in
-- every Luau environment.
local function globalFn(name)
	local ok, value = pcall(function()
		return _G[name] or (getfenv and rawget(getfenv(), name))
	end)
	if ok and type(value) == "function" then
		return value
	end
	return nil
end

local function fileFunctions()
	return globalFn("writefile"), globalFn("readfile"),
		globalFn("isfile"), globalFn("makefolder")
end

function Configuration.new(config)
	local self = setmetatable({}, Configuration)
	config = config or {}
	self.enabled = config.Enabled == true
	self.fileName = config.FileName or "PurpConfig"
	self.folder = config.Folder or "Purp"
	self.flagName = "Purp_" .. self.fileName
	self._data = {}
	self._dirty = false
	if self.enabled then
		self:_load()
	end
	return self
end

function Configuration:_path()
	return self.folder .. "/" .. self.fileName .. ".json"
end

function Configuration:_load()
	local writefile, readfile, isfile, makefolder = fileFunctions()
	if not (writefile and readfile and isfile) then
		return
	end
	local ok, exists = pcall(isfile, self:_path())
	if ok and exists then
		local readOk, contents = pcall(readfile, self:_path())
		if readOk and contents then
			local parseOk, parsed = pcall(function()
				return game:GetService("HttpService"):JSONDecode(contents)
			end)
			if parseOk and type(parsed) == "table" then
				self._data = parsed
			end
		end
	else
		if makefolder then
			pcall(makefolder, self.folder)
		end
	end
end

function Configuration:_save()
	if not self.enabled then
		return
	end
	self._dirty = false
	local writefile = fileFunctions()
	if not writefile then
		return
	end
	local encodedOk, encoded = pcall(function()
		return game:GetService("HttpService"):JSONEncode(self._data)
	end)
	if not encodedOk then
		return
	end
	pcall(writefile, self:_path(), encoded)
end

function Configuration:_scheduleSave()
	if self._dirty then
		return
	end
	self._dirty = true
	task.defer(function()
		self:_save()
	end)
end

function Configuration:Get(key, default)
	if not self.enabled then
		return default
	end
	local value = self._data[key]
	if value == nil then
		return default
	end
	return value
end

function Configuration:Set(key, value)
	if not self.enabled then
		return
	end
	self._data[key] = value
	self:_scheduleSave()
end

function Configuration:HasKey(key)
	return self._data[key] ~= nil
end

function Configuration:Clear()
	table.clear(self._data)
	self:_scheduleSave()
end

function Configuration:Destroy()
	self._data = {}
end

return Configuration

end
__PURP_MODULES["Core/Icon"] = function(__purp_require)
-- Core/Icon.lua
-- Programmatic Lucide-style line icon renderer.
--
-- Icons are described on a 24x24 grid using simple primitives (line, circle,
-- rect, polyline). The renderer scales them to a target pixel size, applies a
-- UIStroke of the requested color and produces crisp 1.5-2px line icons. This
-- avoids requiring image assets, which keeps Purp self-contained.
--
-- Icon names map to the Lucide set where possible. Add new icons by adding an
-- entry to the ICONS table.

local Utilities = __purp_require("Core/Utilities")

local Icon = {}

-- Each icon is a list of shapes. Shape types:
--   { type = "line",     p1 = {x,y}, p2 = {x,y} }
--   { type = "polyline", points = { {x,y}, ... } }
--   { type = "circle",   c = {x,y}, r = n, filled = false }
--   { type = "rect",     p = {x,y}, w = n, h = n, filled = false, radius = n }
--
-- Coordinates use the Lucide 24x24 grid. Default stroke is centered by using a
-- Frame with BackgroundTransparency and a UIStroke.

local ICONS = {
	home = {
		{ type = "polyline", points = { { 3, 11 }, { 12, 3 }, { 21, 11 } } },
		{ type = "polyline", points = { { 5, 10 }, { 5, 20 }, { 19, 20 }, { 19, 10 } } },
		{ type = "line", p1 = { 10, 20 }, p2 = { 10, 14 } },
		{ type = "line", p1 = { 14, 20 }, p2 = { 14, 14 } },
	},
	sprout = {
		-- pot
		{ type = "polyline", points = { { 8, 14 }, { 10, 20 }, { 14, 20 }, { 16, 14 } } },
		{ type = "line", p1 = { 7, 14 }, p2 = { 17, 14 } },
		-- stem
		{ type = "line", p1 = { 12, 14 }, p2 = { 12, 9 } },
		-- left leaf
		{ type = "polyline", points = { { 12, 11 }, { 8, 11 }, { 7, 8 }, { 10, 8 }, { 12, 9 } } },
		-- right leaf
		{ type = "polyline", points = { { 12, 9 }, { 14, 7 }, { 17, 7 }, { 17, 10 }, { 14, 10 } } },
	},
	["trending-up"] = {
		{ type = "polyline", points = { { 3, 17 }, { 9, 11 }, { 13, 15 }, { 21, 7 } } },
		{ type = "polyline", points = { { 16, 7 }, { 21, 7 }, { 21, 12 } } },
	},
	shield = {
		{ type = "polyline", points = { { 12, 3 }, { 4, 6 }, { 4, 12 }, { 12, 21 }, { 20, 12 }, { 20, 6 } } },
	},
	["shield-check"] = {
		{ type = "polyline", points = { { 12, 3 }, { 4, 6 }, { 4, 12 }, { 12, 21 }, { 20, 12 }, { 20, 6 } } },
		{ type = "polyline", points = { { 9, 12 }, { 11.5, 14.5 }, { 15.5, 10.5 } } },
	},
	swords = {
		-- crossed sword blades
		{ type = "line", p1 = { 4, 20 }, p2 = { 14, 10 } },
		{ type = "line", p1 = { 20, 4 }, p2 = { 10, 14 } },
		-- guards
		{ type = "line", p1 = { 13, 8 }, p2 = { 16, 11 } },
		{ type = "line", p1 = { 8, 13 }, p2 = { 11, 16 } },
		-- pommels
		{ type = "line", p1 = { 4, 20 }, p2 = { 5.5, 18.5 } },
		{ type = "line", p1 = { 20, 4 }, p2 = { 18.5, 5.5 } },
	},
	zap = {
		{ type = "polyline", points = { { 13, 2 }, { 4, 14 }, { 11, 14 }, { 10, 22 }, { 20, 9 }, { 13, 9 } } },
	},
	eye = {
		-- capsule outline (two small circles + connecting lines)
		{ type = "circle", c = { 12, 12 }, r = 2.2, filled = true },
		{ type = "polyline", points = { { 2.5, 12 }, { 5, 8.5 }, { 12, 5.5 }, { 19, 8.5 }, { 21.5, 12 } } },
		{ type = "polyline", points = { { 2.5, 12 }, { 5, 15.5 }, { 12, 18.5 }, { 19, 15.5 }, { 21.5, 12 } } },
	},
	server = {
		{ type = "rect", p = { 3, 4 }, w = 18, h = 7, radius = 2 },
		{ type = "rect", p = { 3, 13 }, w = 18, h = 7, radius = 2 },
		{ type = "line", p1 = { 7, 7.5 }, p2 = { 7.01, 7.5 } },
		{ type = "line", p1 = { 7, 16.5 }, p2 = { 7.01, 16.5 } },
	},
	["git-branch"] = {
		{ type = "line", p1 = { 6, 3 }, p2 = { 6, 15 } },
		{ type = "line", p1 = { 18, 9 }, p2 = { 18, 21 } },
		{ type = "polyline", points = { { 6, 9 }, { 9, 9 }, { 12, 9 }, { 15, 9 }, { 18, 9 } } },
		{ type = "circle", c = { 6, 3 }, r = 1.8 },
		{ type = "circle", c = { 18, 21 }, r = 1.8 },
		{ type = "circle", c = { 6, 18 }, r = 1.8 },
	},
	["line-chart"] = {
		{ type = "line", p1 = { 3, 20 }, p2 = { 21, 20 } },
		{ type = "line", p1 = { 3, 20 }, p2 = { 3, 4 } },
		{ type = "polyline", points = { { 7, 15 }, { 10, 11 }, { 13, 14 }, { 17, 8 }, { 20, 10 } } },
	},
	cloud = {
		{ type = "circle", c = { 7, 15 }, r = 3.2 },
		{ type = "circle", c = { 11, 11 }, r = 3.4 },
		{ type = "circle", c = { 16, 13 }, r = 3 },
	},
	calendar = {
		{ type = "rect", p = { 3, 5 }, w = 18, h = 16, radius = 2 },
		{ type = "line", p1 = { 3, 10 }, p2 = { 21, 10 } },
		{ type = "line", p1 = { 8, 3 }, p2 = { 8, 7 } },
		{ type = "line", p1 = { 16, 3 }, p2 = { 16, 7 } },
	},
	link = {
		{ type = "polyline", points = { { 9, 15 }, { 14, 10 } } },
		{ type = "circle", c = { 8, 12 }, r = 3 },
		{ type = "circle", c = { 16, 12 }, r = 3 },
	},
	["chevron-down"] = {
		{ type = "polyline", points = { { 6, 9 }, { 12, 15 }, { 18, 9 } } },
	},
	["chevron-up"] = {
		{ type = "polyline", points = { { 6, 15 }, { 12, 9 }, { 18, 15 } } },
	},
	["chevron-right"] = {
		{ type = "polyline", points = { { 9, 6 }, { 15, 12 }, { 9, 18 } } },
	},
	x = {
		{ type = "line", p1 = { 6, 6 }, p2 = { 18, 18 } },
		{ type = "line", p1 = { 18, 6 }, p2 = { 6, 18 } },
	},
	minus = {
		{ type = "line", p1 = { 5, 12 }, p2 = { 19, 12 } },
	},
	square = {
		{ type = "rect", p = { 5, 5 }, w = 14, h = 14, radius = 1 },
	},
	check = {
		{ type = "polyline", points = { { 5, 12.5 }, { 10, 17.5 }, { 19, 7 } } },
	},
	search = {
		{ type = "circle", c = { 11, 11 }, r = 6 },
		{ type = "line", p1 = { 16, 16 }, p2 = { 20.5, 20.5 } },
	},
	power = {
		{ type = "line", p1 = { 12, 3 }, p2 = { 12, 12 } },
		{ type = "polyline", points = { { 6.5, 6.5 }, { 5, 9 }, { 5, 14 }, { 8, 18 }, { 16, 18 }, { 19, 14 }, { 19, 9 }, { 17.5, 6.5 } } },
	},
	copy = {
		{ type = "rect", p = { 9, 9 }, w = 11, h = 11, radius = 2 },
		{ type = "polyline", points = { { 5, 15 }, { 5, 5 }, { 15, 5 } } },
	},
	trash = {
		{ type = "polyline", points = { { 4, 7 }, { 20, 7 } } },
		{ type = "polyline", points = { { 9, 7 }, { 9, 5 }, { 15, 5 }, { 15, 7 } } },
		{ type = "polyline", points = { { 6, 7 }, { 7, 20 }, { 17, 20 }, { 18, 7 } } },
	},
	folder = {
		{ type = "polyline", points = { { 3, 7 }, { 10, 7 }, { 12, 9 }, { 21, 9 }, { 21, 18 }, { 3, 18 } } },
	},
	settings = {
		-- sliders-horizontal
		{ type = "line", p1 = { 3, 7 }, p2 = { 14, 7 } },
		{ type = "line", p1 = { 18, 7 }, p2 = { 21, 7 } },
		{ type = "line", p1 = { 3, 17 }, p2 = { 8, 17 } },
		{ type = "line", p1 = { 12, 17 }, p2 = { 21, 17 } },
		{ type = "circle", c = { 16, 7 }, r = 2 },
		{ type = "circle", c = { 10, 17 }, r = 2 },
	},
	info = {
		{ type = "circle", c = { 12, 12 }, r = 9 },
		{ type = "line", p1 = { 12, 11 }, p2 = { 12, 16 } },
		{ type = "line", p1 = { 12, 8 }, p2 = { 12.01, 8 } },
	},
	alert = {
		{ type = "polyline", points = { { 12, 3 }, { 22, 20 }, { 2, 20 } } },
		{ type = "line", p1 = { 12, 10 }, p2 = { 12, 14 } },
		{ type = "line", p1 = { 12, 17.5 }, p2 = { 12.01, 17.5 } },
	},
	["arrow-right"] = {
		{ type = "line", p1 = { 5, 12 }, p2 = { 19, 12 } },
		{ type = "polyline", points = { { 13, 6 }, { 19, 12 }, { 13, 18 } } },
	},
	key = {
		{ type = "circle", c = { 8, 15 }, r = 4 },
		{ type = "line", p1 = { 10.8, 12.2 }, p2 = { 21, 3 } },
		{ type = "line", p1 = { 18, 6 }, p2 = { 16, 6 } },
		{ type = "line", p1 = { 15, 9 }, p2 = { 13, 9 } },
	},
	user = {
		{ type = "circle", c = { 12, 8 }, r = 4 },
		{ type = "polyline", points = { { 4, 21 }, { 6, 17 }, { 12, 15 }, { 18, 17 }, { 20, 21 } } },
	},
	lock = {
		{ type = "rect", p = { 4, 11 }, w = 16, h = 10, radius = 2 },
		{ type = "polyline", points = { { 8, 11 }, { 8, 8 }, { 12, 5 }, { 16, 8 }, { 16, 11 } } },
		{ type = "circle", c = { 12, 16 }, r = 1.2, filled = true },
	},
	globe = {
		{ type = "circle", c = { 12, 12 }, r = 9 },
		{ type = "line", p1 = { 3, 12 }, p2 = { 21, 12 } },
		{ type = "polyline", points = { { 12, 3 }, { 15, 7 }, { 15, 17 }, { 12, 21 } } },
		{ type = "polyline", points = { { 12, 3 }, { 9, 7 }, { 9, 17 }, { 12, 21 } } },
	},
	bell = {
		{ type = "polyline", points = { { 6, 16 }, { 6, 11 }, { 12, 5 }, { 18, 11 }, { 18, 16 }, { 20, 18 }, { 4, 18 } } },
		{ type = "line", p1 = { 10, 18 }, p2 = { 14, 18 } },
	},
	refresh = {
		{ type = "polyline", points = { { 4, 9 }, { 4, 4 }, { 9, 4 } } },
		{ type = "polyline", points = { { 20, 15 }, { 20, 20 }, { 15, 20 } } },
		{ type = "polyline", points = { { 4, 4 }, { 12, 12 }, { 16, 8 }, { 20, 4 } } },
		{ type = "polyline", points = { { 4, 20 }, { 12, 12 }, { 16, 16 }, { 20, 20 } } },
	},
	["menu"] = {
		{ type = "line", p1 = { 4, 7 }, p2 = { 20, 7 } },
		{ type = "line", p1 = { 4, 12 }, p2 = { 20, 12 } },
		{ type = "line", p1 = { 4, 17 }, p2 = { 20, 17 } },
	},
	["circle"] = {
		{ type = "circle", c = { 12, 12 }, r = 8 },
	},
	["circle-dot"] = {
		{ type = "circle", c = { 12, 12 }, r = 8 },
		{ type = "circle", c = { 12, 12 }, r = 3, filled = true },
	},
	["activity"] = {
		{ type = "polyline", points = { { 3, 12 }, { 7, 12 }, { 9, 6 }, { 13, 18 }, { 15, 12 }, { 21, 12 } } },
	},
	["droplet"] = {
		{ type = "polyline", points = { { 12, 3 }, { 6, 11 }, { 6, 15 }, { 12, 21 }, { 18, 15 }, { 18, 11 } } },
	},
	["flame"] = {
		{ type = "polyline", points = { { 12, 3 }, { 12, 6 }, { 9, 8 }, { 8, 12 }, { 9, 16 }, { 12, 21 } } },
		{ type = "polyline", points = { { 12, 3 }, { 15, 7 }, { 17, 10 }, { 17, 14 }, { 15, 17 }, { 12, 21 } } },
	},
	["star"] = {
		{ type = "polyline", points = { { 12, 3 }, { 14.5, 9 }, { 21, 9.5 }, { 16, 14 }, { 17.5, 20.5 }, { 12, 17 }, { 6.5, 20.5 }, { 8, 14 }, { 3, 9.5 }, { 9.5, 9 } } },
	},
}

function Icon.has(name)
	return ICONS[string.lower(tostring(name))] ~= nil
end

function Icon.list()
	local list = {}
	for name in pairs(ICONS) do
		table.insert(list, name)
	end
	table.sort(list)
	return list
end

local function buildLine(container, shape, scale, color, strokeThickness)
	local p1, p2 = shape.p1, shape.p2
	local x1, y1 = p1[1], p1[2] or p1[1]
	local x2, y2 = p2[1], p2[2] or p2[1]

	local minX, maxX = math.min(x1, x2), math.max(x1, x2)
	local minY, maxY = math.min(y1, y2), math.max(y1, y2)
	local width = maxX - minX
	local height = maxY - minY

	-- Treat a dot (zero-length) as a filled circle sized like a stroke cap.
	if width < 0.05 and height < 0.05 then
		local dot = Utilities.create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(x1 / 24, 0, y1 / 24, 0),
			Size = UDim2.new(0, strokeThickness, 0, strokeThickness),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			Parent = container,
		})
		Utilities.corner(999, dot)
		return
	end

	-- Use the true line length and rotation angle so diagonal strokes keep
	-- their thickness (a bounding-box sized frame would distort when rotated).
	local dx = x2 - x1
	local dy = y2 - y1
	local length = math.sqrt(dx * dx + dy * dy)
	local angle = math.deg(Utilities.atan2(dy, dx))
	local midX = (x1 + x2) / 2
	local midY = (y1 + y2) / 2

	local frame = Utilities.create("Frame", {
		BackgroundColor3 = color,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(midX / 24, 0, midY / 24, 0),
		Size = UDim2.new(length / 24, 0, 0, strokeThickness),
		Rotation = angle,
		BorderSizePixel = 0,
		Parent = container,
	})
	-- Round the caps so lines feel like proper Lucide strokes.
	Utilities.corner(strokeThickness, frame)
end

local function buildPolyline(container, shape, scale, color, strokeThickness)
	local points = shape.points
	for i = 1, #points - 1 do
		buildLine(container, { p1 = points[i], p2 = points[i + 1] }, scale, color, strokeThickness)
	end
end

local function buildCircle(container, shape, scale, color, strokeThickness)
	local r = shape.r
	local c = shape.c
	local frame = Utilities.create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(c[1] / 24, 0, c[2] / 24, 0),
		Size = UDim2.new((r * 2) / 24, 0, (r * 2) / 24, 0),
		BackgroundColor3 = color,
		BackgroundTransparency = shape.filled and 0 or 1,
		BorderSizePixel = 0,
		Parent = container,
	})
	Utilities.corner(999, frame)
	if not shape.filled then
		Utilities.create("UIStroke", {
			Color = color,
			Thickness = strokeThickness,
			LineJoinMode = Enum.LineJoinMode.Round,
			Parent = frame,
		})
	end
end

local function buildRect(container, shape, scale, color, strokeThickness)
	local p, w, h = shape.p, shape.w, shape.h
	local frame = Utilities.create("Frame", {
		Position = UDim2.new(p[1] / 24, 0, p[2] / 24, 0),
		Size = UDim2.new(w / 24, 0, h / 24, 0),
		BackgroundColor3 = color,
		BackgroundTransparency = shape.filled and 0 or 1,
		BorderSizePixel = 0,
		Parent = container,
	})
	Utilities.corner(shape.radius or 1, frame)
	if not shape.filled then
		Utilities.create("UIStroke", {
			Color = color,
			Thickness = strokeThickness,
			LineJoinMode = Enum.LineJoinMode.Round,
			Parent = frame,
		})
	end
end

-- Render an icon into a container. Clears any prior children.
function Icon.render(container, name, color, size)
	for _, child in ipairs(container:GetChildren()) do
		child:Destroy()
	end
	if not name then
		return false
	end
	local icon = ICONS[string.lower(tostring(name))]
	if not icon then
		return false
	end
	color = color or Color3.fromRGB(240, 240, 240)
	size = size or 20
	-- Stroke thickness in real pixels. 24-grid icons at ~20px look best with
	-- ~1.8px strokes. Scale a little with size.
	local strokeThickness = math.max(1.2, size * 0.095)
	local scale = size / 24

	container.Size = UDim2.fromOffset(size, size)
	container:SetAttribute("IconName", string.lower(tostring(name)))
	container:SetAttribute("IconColor", color)

	for _, shape in ipairs(icon) do
		if shape.type == "line" then
			buildLine(container, shape, scale, color, strokeThickness)
		elseif shape.type == "polyline" then
			buildPolyline(container, shape, scale, color, strokeThickness)
		elseif shape.type == "circle" then
			buildCircle(container, shape, scale, color, strokeThickness)
		elseif shape.type == "rect" then
			buildRect(container, shape, scale, color, strokeThickness)
		end
	end
	return true
end

-- Create a new icon frame parented to `parent`. Returns the frame. Callers
-- can recolor via Icon.setColor or by replacing with Icon.render.
function Icon.new(name, color, size, parent)
	local frame = Utilities.create("Frame", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size or 20, size or 20),
		Parent = parent,
	})
	Icon.render(frame, name, color, size)
	return frame
end

-- Change the color of an already-rendered icon by re-rendering it.
function Icon.setColor(frame, color)
	local name = frame:GetAttribute("IconName")
	-- We rely on storing the name; if not present we fall back to walking
	-- children (which keeps colors). Safer: re-render if name stored.
	if name then
		Icon.render(frame, name, color, frame.AbsoluteSize.X)
	end
end

return Icon

end
__PURP_MODULES["Core/Notification"] = function(__purp_require)
-- Core/Notification.lua
-- Floating notification cards. A single container is created on first use and
-- anchored to a configurable corner. Notifications slide/fade in, stay for a
-- configurable duration, then slide/fade out and are destroyed.

local Utilities = __purp_require("Core/Utilities")
local Theme = __purp_require("Core/Theme")
local Animation = __purp_require("Core/Animation")
local Icon = __purp_require("Core/Icon")

local CoreGui = game:GetService("CoreGui")

local Notification = {}

local TYPE_META = {
	Success = { icon = "check", color = "Success" },
	Error = { icon = "alert", color = "Error" },
	Warning = { icon = "alert", color = "Warning" },
	Info = { icon = "info", color = "Info" },
}

local POSITION_MAP = {
	TopLeft = UDim2.new(0, 24, 0, 24),
	TopRight = UDim2.new(1, -24, 0, 24),
	BottomLeft = UDim2.new(0, 24, 1, -24),
	BottomRight = UDim2.new(1, -24, 1, -24),
	Top = UDim2.new(0.5, 0, 0, 24),
	Bottom = UDim2.new(0.5, 0, 1, -24),
}

local containers = {}

local function getGui()
	local localPlayer = Utilities.getLocalPlayer()
	if localPlayer then
		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
		if playerGui then
			local existing = playerGui:FindFirstChild("PurpNotifications")
			if existing then
				return existing
			end
			local gui = Utilities.create("ScreenGui", {
				Name = "PurpNotifications",
				ResetOnSpawn = false,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				IgnoreGuiInset = true,
				DisplayOrder = 100,
				Parent = playerGui,
			})
			return gui
		end
	end
	-- Executor fallback
	local ok, existing = pcall(function()
		return CoreGui:FindFirstChild("PurpNotifications")
	end)
	if ok and existing then
		return existing
	end
	local gui
	pcall(function()
		gui = Utilities.create("ScreenGui", {
			Name = "PurpNotifications",
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			IgnoreGuiInset = true,
			DisplayOrder = 100,
			Parent = CoreGui,
		})
	end)
	return gui
end

local function getContainer(position)
	local key = position or "TopRight"
	if containers[key] and containers[key].Parent then
		return containers[key]
	end

	local gui = getGui()
	local anchor = POSITION_MAP[key] or POSITION_MAP.TopRight
	local isTop = string.find(key, "Top") ~= nil
	local isLeft = string.find(key, "Left") ~= nil
	local isCenter = key == "Top" or key == "Bottom"

	local container = Utilities.create("Frame", {
		Name = "NotificationContainer_" .. key,
		BackgroundTransparency = 1,
		Position = anchor,
		-- Responsive: up to 360px wide on desktop, 90% on narrow screens.
		Size = UDim2.new(0, 360, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		AnchorPoint = Vector2.new(
			isCenter and 0.5 or (isLeft and 0 or 1),
			isTop and 0 or 1
		),
		Parent = gui,
	})
	-- Cap width on small screens
	local scale = Utilities.create("UISizeConstraint", {
		MaxSize = Vector2.new(360, math.huge),
		Parent = container,
	})
	Utilities.create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = isCenter
			and Enum.HorizontalAlignment.Center
			or (isLeft and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right),
		VerticalAlignment = isTop and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Bottom,
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = container,
	})
	containers[key] = container
	return container
end

local function buildCard(options, theme)
	local typeMeta = TYPE_META[options.Type] or TYPE_META.Info
	local accentColor = theme[typeMeta.color] or theme.Info

	local card = Utilities.create("Frame", {
		Name = "Notification",
		BackgroundColor3 = theme.Card,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	})

	local inner = Utilities.create("Frame", {
		Name = "Inner",
		BackgroundColor3 = theme.Card,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		Parent = card,
	})
	Utilities.corner(12, inner)
	Utilities.stroke(theme.Border, 1, 0, inner)

	-- Accent strip on the left
	local accent = Utilities.create("Frame", {
		Name = "Accent",
		BackgroundColor3 = accentColor,
		Size = UDim2.fromOffset(3, 0),
		Position = UDim2.fromOffset(0, 10),
		BorderSizePixel = 0,
		Parent = inner,
	})
	Utilities.corner(2, accent)

	local padding = Utilities.create("UIPadding", {
		PaddingTop = UDim.new(0, 14),
		PaddingBottom = UDim.new(0, 14),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 14),
		Parent = inner,
	})

	local iconHolder = Utilities.create("Frame", {
		Name = "IconHolder",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(22, 22),
		Position = UDim2.fromOffset(14, 14),
		Parent = inner,
	})
	Icon.render(iconHolder, typeMeta.icon, accentColor, 20)

	local contentHolder = Utilities.create("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(44, 12),
		Size = UDim2.new(1, -44, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = inner,
	})

	local titleLabel
	if options.Title and options.Title ~= "" then
		titleLabel = Utilities.create("TextLabel", {
			Name = "Title",
			BackgroundTransparency = 1,
			Font = theme.FontSemibold,
			TextSize = 14,
			TextColor3 = theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
			Text = options.Title,
			Parent = contentHolder,
		})
	end

	if options.Content and options.Content ~= "" then
		local content = Utilities.create("TextLabel", {
			Name = "Description",
			BackgroundTransparency = 1,
			Font = theme.Font,
			TextSize = 13,
			TextColor3 = theme.SecondaryText,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			Size = UDim2.new(1, 0, 0, 0),
			Text = options.Content,
			Parent = contentHolder,
		})
		if titleLabel then
			content.Position = UDim2.fromOffset(0, 20)
		end
	end

	return card, inner, accent
end

function Notification.Notify(options)
	options = options or {}
	local theme = Theme.get()
	local container = getContainer(options.Position)

	local card, inner, accent = buildCard(options, theme)
	card.LayoutOrder = tick()

	-- Entry/exit direction: slide toward the screen edge the container is
	-- anchored to. Position is driven by UIListLayout so we only animate the
	-- X offset and fade the inner surface.
	local anchor = container.AnchorPoint
	local enterOffset = 40
	if anchor.X < 0.5 then
		enterOffset = -40
	elseif anchor.X == 0.5 then
		enterOffset = 0
	end

	card.Position = UDim2.new(0, enterOffset, 0, 0)
	card.BackgroundTransparency = 1
	inner.BackgroundTransparency = 1

	card.Parent = container

	Animation.tween(card, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0, 0, 0, 0),
	})
	Animation.tween(inner, TweenInfo.new(0.2), {
		BackgroundTransparency = 0,
	})

	local duration = options.Duration or 4
	if duration > 0 then
		task.delay(duration, function()
			if card.Parent then
				Notification.Dismiss(card)
			end
		end)
	end

	return card
end

function Notification.Dismiss(card)
	if not card or not card.Parent then
		return
	end
	local anchor = card.Parent.AnchorPoint
	local exitOffset = 40
	if anchor.X < 0.5 then
		exitOffset = -40
	elseif anchor.X == 0.5 then
		exitOffset = 0
	end
	local inner = card:FindFirstChild("Inner")
	Animation.tween(card, TweenInfo.new(0.22, Enum.EasingStyle.Quad), {
		Position = UDim2.new(0, exitOffset, 0, 0),
	})
	if inner then
		Animation.tween(inner, TweenInfo.new(0.2), { BackgroundTransparency = 1 })
	end
	task.wait(0.24)
	if card and card.Parent then
		card:Destroy()
	end
end

-- Change the default notification position globally.
function Notification.SetPosition(position)
	-- Simply creates/looks up the new container; new notifications use it.
	return getContainer(position)
end

return Notification

end
__PURP_MODULES["Core/Signal"] = function(__purp_require)
-- Core/Signal.lua
-- Tiny synchronous signal implementation. Used for theme changes, value
-- changes and internal events.

local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({
		_handlers = {},
		_firing = false,
		_deferredRemovals = {},
	}, Signal)
end

function Signal:Connect(handler)
	assert(type(handler) == "function", "Signal:Connect expects a function")
	local entry = { fn = handler, connected = true }
	table.insert(self._handlers, entry)
	return function()
		self:_disconnect(entry)
	end
end

function Signal:_disconnect(entry)
	if not entry.connected then
		return
	end
	entry.connected = false
	self._deferredRemovals[entry] = true
	if not self._firing then
		self:_sweep()
	end
end

function Signal:_sweep()
	for i = #self._handlers, 1, -1 do
		if not self._handlers[i].connected then
			table.remove(self._handlers, i)
		end
	end
	table.clear(self._deferredRemovals)
end

function Signal:Fire(...)
	self._firing = true
	for _, entry in ipairs(self._handlers) do
		if entry.connected then
			task.spawn(entry.fn, ...)
		end
	end
	self._firing = false
	self:_sweep()
end

function Signal:Wait()
	local thread = coroutine.running()
	local disconnect
	disconnect = self:Connect(function(...)
		disconnect()
		task.spawn(thread, ...)
	end)
	return coroutine.yield()
end

function Signal:DisconnectAll()
	for _, entry in ipairs(self._handlers) do
		entry.connected = false
	end
	table.clear(self._handlers)
end

function Signal:Destroy()
	self:DisconnectAll()
end

return Signal

end
__PURP_MODULES["Core/Theme"] = function(__purp_require)
-- Core/Theme.lua
-- Centralized theme. Components subscribe with Theme:bind(callback) and are
-- re-applied whenever the theme changes. Theme values are Color3s plus a few
-- font/number tokens.

local Signal = __purp_require("Core/Signal")
local Utilities = __purp_require("Core/Utilities")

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

end
__PURP_MODULES["Core/Utilities"] = function(__purp_require)
-- Core/Utilities.lua
-- Small, dependency-free helpers used everywhere in Purp.

local Utilities = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

function Utilities.assign(target, source)
	if source == nil then
		return target
	end
	for key, value in pairs(source) do
		target[key] = value
	end
	return target
end

-- Create an Instance, applying properties cleanly. Parent is applied last so
-- geometry/children settle in a single pass.
function Utilities.create(className, props, children)
	local instance = Instance.new(className)
	children = children or {}
	if props then
		for key, value in pairs(props) do
			if key ~= "Parent" then
				instance[key] = value
			end
		end
	end
	for _, child in ipairs(children) do
		if child then
			child.Parent = instance
		end
	end
	if props and props.Parent then
		instance.Parent = props.Parent
	end
	return instance
end

function Utilities.corner(radius, parent)
	return Utilities.create("UICorner", {
		CornerRadius = UDim.new(0, radius or 8),
		Parent = parent,
	})
end

function Utilities.stroke(color, thickness, transparency, parent)
	return Utilities.create("UIStroke", {
		Color = color or Color3.new(1, 1, 1),
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
		Parent = parent,
	})
end

function Utilities.padding(px, parent)
	if typeof(px) == "number" then
		return Utilities.create("UIPadding", {
			PaddingTop = UDim.new(0, px),
			PaddingBottom = UDim.new(0, px),
			PaddingLeft = UDim.new(0, px),
			PaddingRight = UDim.new(0, px),
			Parent = parent,
		})
	end
	return Utilities.create("UIPadding", {
		PaddingTop = UDim.new(0, px.top or 0),
		PaddingBottom = UDim.new(0, px.bottom or 0),
		PaddingLeft = UDim.new(0, px.left or 0),
		PaddingRight = UDim.new(0, px.right or 0),
		Parent = parent,
	})
end

function Utilities.listLayout(direction, padding, align, parent)
	local horizontal = direction == Enum.FillDirection.Horizontal
		or direction == "Horizontal"
	return Utilities.create("UIListLayout", {
		FillDirection = horizontal and Enum.FillDirection.Horizontal
			or Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, padding or 0),
		HorizontalAlignment = horizontal
			and (align or Enum.HorizontalAlignment.Left)
			or Enum.HorizontalAlignment.Left,
		VerticalAlignment = horizontal
			and Enum.VerticalAlignment.Center
			or (align or Enum.VerticalAlignment.Top),
		Parent = parent,
	})
end

function Utilities.clamp(value, minValue, maxValue)
	if value < minValue then
		return minValue
	elseif value > maxValue then
		return maxValue
	end
	return value
end

function Utilities.lerp(a, b, t)
	return a + (b - a) * t
end

function Utilities.round(value, decimals)
	local multiplier = 10 ^ (decimals or 0)
	return math.floor(value * multiplier + 0.5) / multiplier
end

function Utilities.decimalCount(value)
	local text = tostring(value)
	local dot = string.find(text, ".", 1, true)
	if not dot then
		return 0
	end
	return #text - dot
end

function Utilities.map(x, inMin, inMax, outMin, outMax)
	return (x - inMin) * (outMax - outMin) / (inMax - inMin) + outMin
end

-- atan2 polyfill (Lua 5.3+ deprecated math.atan2 in favor of math.atan(y,x))
function Utilities.atan2(y, x)
	if math.atan2 then
		return math.atan2(y, x)
	end
	return math.atan(y, x)
end

-- Inverse lerp: t where x sits between a and b.
function Utilities.inverseLerp(a, b, x)
	if a == b then
		return 0
	end
	return (x - a) / (b - a)
end

function Utilities.deepCopy(t)
	local copy = {}
	for key, value in pairs(t) do
		if type(value) == "table" then
			copy[key] = Utilities.deepCopy(value)
		else
			copy[key] = value
		end
	end
	return copy
end

-- Merge two tables (shallow). Values in override take precedence.
function Utilities.merge(base, override)
	local result = {}
	for key, value in pairs(base) do
		result[key] = value
	end
	if override then
		for key, value in pairs(override) do
			result[key] = value
		end
	end
	return result
end

-- Connect a signal and return a function that disconnects it.
function Utilities.connect(signal, callback)
	local connection = signal:Connect(callback)
	return function()
		connection:Disconnect()
	end
end

-- Disconnect every connection in an array.
function Utilities.disconnectAll(connections)
	if not connections then
		return
	end
	for _, connection in ipairs(connections) do
		if connection then
			if typeof(connection) == "RBXScriptConnection" then
				connection:Disconnect()
			elseif type(connection) == "function" then
				connection()
			elseif type(connection) == "table" and connection.Disconnect then
				connection:Disconnect()
			end
		end
	end
	table.clear(connections)
end

function Utilities.isMobile()
	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		return true
	end
	return false
end

function Utilities.platform()
	if Utilities.isMobile() then
		return "Mobile"
	end
	return "PC"
end

local localPlayer
function Utilities.getLocalPlayer()
	if localPlayer then
		return localPlayer
	end
	local success, player = pcall(function()
		return Players.LocalPlayer
	end)
	if success and player then
		localPlayer = player
		return localPlayer
	end
	-- Fallback for unusual environments
	player = Players:GetPlayers()[1]
	localPlayer = player
	return localPlayer
end

function Utilities.waitForChild(parent, className, name, timeout)
	local deadline = tick() + (timeout or 5)
	repeat
		local found = parent:FindFirstChildOfClass(className)
		if found and (not name or found.Name == name) then
			return found
		end
		RunService.Heartbeat:Wait()
	until tick() > deadline
	return nil
end

function Utilities.warn(message)
	warn("[Purp] " .. tostring(message))
end

-- Format a number for display (strip trailing .0)
function Utilities.formatNumber(value)
	if type(value) == "number" then
		if value == math.floor(value) then
			return tostring(math.floor(value))
		end
		return tostring(Utilities.round(value, 2))
	end
	return tostring(value)
end

-- Convert a KeyCode / Enum to a friendly display name
function Utilities.keyCodeName(keyCode)
	if typeof(keyCode) == "EnumItem" then
		return keyCode.Name
	end
	return tostring(keyCode)
end

function Utilities.findEnumKeyCode(name)
	if typeof(name) == "EnumItem" then
		return name
	end
	if type(name) == "string" then
		local success, value = pcall(function()
			return Enum.KeyCode[name]
		end)
		if success and value then
			return value
		end
	end
	return nil
end

return Utilities

end
__PURP_MODULES["Tabs/Section"] = function(__purp_require)
-- Tabs/Section.lua
-- A rounded dark card with a semibold title and stacked controls inside.
-- Sections use a UIListLayout; every component sets its LayoutOrder based on
-- an internal counter so the order matches the call order.

local Utilities = __purp_require("Core/Utilities")
local Theme = __purp_require("Core/Theme")
local Animation = __purp_require("Core/Animation")
local Common = __purp_require("Components/Common")

local Button = __purp_require("Components/Button")
local Toggle = __purp_require("Components/Toggle")
local Slider = __purp_require("Components/Slider")
local Dropdown = __purp_require("Components/Dropdown")
local Input = __purp_require("Components/Input")
local Label = __purp_require("Components/Label")
local Paragraph = __purp_require("Components/Paragraph")
local Keybind = __purp_require("Components/Keybind")

local Section = {}
Section.__index = Section

function Section.new(parent, title, layoutOrder, context)
	local self = setmetatable({}, Section)
	self._cleanup = Common.cleanup()
	self._context = context or {}
	self._order = 0
	self._children = {}

	local theme = Theme.get()

	local card = Utilities.create("Frame", {
		Name = "PurpSection",
		BackgroundColor3 = theme.Card,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		LayoutOrder = layoutOrder or 0,
		Parent = parent,
	})
	Utilities.corner(12, card)
	Utilities.stroke(theme.Border, 1, 0, card)
	Utilities.padding({ top = 18, bottom = 18, left = 18, right = 18 }, card)
	self.Instance = card
	self._cleanup:AddInstance(card)

	local list = Utilities.create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = card,
	})
	self._list = list

	local titleLabel = Utilities.create("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Font = theme.FontSemibold,
		TextSize = 15,
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = title or "Section",
		Size = UDim2.new(1, 0, 0, 22),
		LayoutOrder = 0,
		Parent = card,
	})
	self._title = titleLabel

	-- Small spacer so controls begin 4px under the title
	local spacer = Utilities.create("Frame", {
		Name = "Spacer",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 2),
		LayoutOrder = 1,
		Parent = card,
	})

	self._order = 2

	self._cleanup:AddConnection(Theme.changed():Connect(function(newTheme)
		self:_applyTheme(newTheme)
	end))

	return self
end

function Section:_nextOrder()
	self._order = self._order + 1
	return self._order
end

function Section:_track(component)
	table.insert(self._children, component)
	return component
end

function Section:CreateButton(options)
	return self:_track(Button.new(self.Instance, options, self:_nextOrder(), self._context))
end

function Section:CreateToggle(options)
	return self:_track(Toggle.new(self.Instance, options, self:_nextOrder(), self._context.config))
end

function Section:CreateSlider(options)
	return self:_track(Slider.new(self.Instance, options, self:_nextOrder(), self._context.config))
end

function Section:CreateDropdown(options)
	return self:_track(Dropdown.new(self.Instance, options, self:_nextOrder(), self._context))
end

function Section:CreateInput(options)
	return self:_track(Input.new(self.Instance, options, self:_nextOrder(), self._context))
end

function Section:CreateLabel(options)
	if type(options) == "string" then
		options = { Text = options }
	end
	return self:_track(Label.new(self.Instance, options, self:_nextOrder()))
end

function Section:CreateParagraph(options)
	if type(options) == "string" then
		options = { Content = options }
	end
	return self:_track(Paragraph.new(self.Instance, options, self:_nextOrder()))
end

function Section:CreateKeybind(options)
	return self:_track(Keybind.new(self.Instance, options, self:_nextOrder(), self._context))
end

-- A thin horizontal divider for grouping controls inside a section.
function Section:CreateDivider()
	local theme = Theme.get()
	local divider = Utilities.create("Frame", {
		Name = "Divider",
		BackgroundColor3 = theme.Divider,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 1),
		LayoutOrder = self:_nextOrder(),
		Parent = self.Instance,
	})
	local object = {
		Instance = divider,
		Destroy = function() divider:Destroy() end,
	}
	table.insert(self._children, object)
	return object
end

-- A blank spacer of the given pixel height.
function Section:AddGap(height)
	local gap = Utilities.create("Frame", {
		Name = "Gap",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, height or 12),
		LayoutOrder = self:_nextOrder(),
		Parent = self.Instance,
	})
	local object = {
		Instance = gap,
		Destroy = function() gap:Destroy() end,
	}
	table.insert(self._children, object)
	return object
end

function Section:SetTitle(title)
	self._title.Text = title
end

function Section:_applyTheme(theme)
	self.Instance.BackgroundColor3 = theme.Card
	self._title.TextColor3 = theme.Text
	self._title.Font = theme.FontSemibold
	local stroke = self.Instance:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = theme.Border
	end
end

function Section:Destroy()
	for _, child in ipairs(self._children) do
		if child.Destroy then
			child:Destroy()
		end
	end
	table.clear(self._children)
	self._cleanup:Destroy()
end

return Section

end
__PURP_MODULES["Tabs/Tab"] = function(__purp_require)
-- Tabs/Tab.lua
-- A single content page: a scrolling frame with a large page title, optional
-- subtitle, and sections stacked below. The page itself is parented into the
-- content scroller only while it is active.

local Utilities = __purp_require("Core/Utilities")
local Theme = __purp_require("Core/Theme")
local Animation = __purp_require("Core/Animation")
local Common = __purp_require("Components/Common")
local Section = __purp_require("Tabs/Section")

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

end
__PURP_MODULES["Window/Sidebar"] = function(__purp_require)
-- Window/Sidebar.lua
-- The left navigation panel. Renders tabs as icon + label rows with a purple
-- vertical accent bar for the active tab. The sidebar scrolls independently
-- when tabs overflow.

local Utilities = __purp_require("Core/Utilities")
local Theme = __purp_require("Core/Theme")
local Animation = __purp_require("Core/Animation")
local Icon = __purp_require("Core/Icon")
local Common = __purp_require("Components/Common")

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

end
__PURP_MODULES["Window/Window"] = function(__purp_require)
-- Window/Window.lua
-- The main Purp window. Owns the top bar (logo, minimize, close), the
-- sidebar, and the content area. Tabs are created via :CreateTab. The window
-- is draggable from the top bar, supports a keybind toggle, minimize and
-- destroy.

local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local Utilities = __purp_require("Core/Utilities")
local Theme = __purp_require("Core/Theme")
local Animation = __purp_require("Core/Animation")
local Icon = __purp_require("Core/Icon")
local Common = __purp_require("Components/Common")
local Sidebar = __purp_require("Window/Sidebar")
local Tab = __purp_require("Tabs/Tab")
local Configuration = __purp_require("Core/Configuration")
local Notification = __purp_require("Core/Notification")

local Window = {}
Window.__index = Window

local SHADOW_ASSET = "rbxassetid://1316045217"

function Window.new(purp, options)
	options = options or {}
	local self = setmetatable({}, Window)
	self._purp = purp
	self._cleanup = Common.cleanup()
	self._tabs = {}
	self._activeTab = nil
	self._minimized = false
	self._closed = false
	self._keybind = nil
	self._keybindMode = "Toggle"

	-- Configuration persistence
	self._config = Configuration.new(options.ConfigurationSaving)
	self._context = {
		window = self,
		config = self._config,
	}

	local theme = Theme.get()
	local localPlayer = Utilities.getLocalPlayer()

	-- ScreenGui
	local guiParent
	if localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui") then
		guiParent = localPlayer:FindFirstChildOfClass("PlayerGui")
	else
		pcall(function()
			guiParent = CoreGui
		end)
	end

	-- Remove a previous Purp gui to avoid duplicates
	local old = guiParent and guiParent:FindFirstChild("Purp")
	if old then
		old:Destroy()
	end

	local screenGui = Utilities.create("ScreenGui", {
		Name = "Purp",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		DisplayOrder = 50,
		Parent = guiParent,
	})
	self._gui = screenGui
	self._cleanup:AddInstance(screenGui)

	-- Top-level overlay (for dropdowns etc.)
	local overlay = Utilities.create("Frame", {
		Name = "Overlay",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = true,
		ZIndex = 40,
		Parent = screenGui,
	})
	self._overlay = overlay
	self._context.overlay = overlay

	-- Window CanvasGroup (enables GroupTransparency open/close animation and
	-- cleanly clips children to the rounded window bounds).
	local window = Utilities.create("CanvasGroup", {
		Name = "Window",
		BackgroundColor3 = theme.WindowBackground,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = self:_computeSize(),
		GroupTransparency = 1,
		Parent = screenGui,
	})
	Utilities.corner(16, window)
	Utilities.stroke(theme.Border, 1, 0, window)
	self._window = window
	self._cleanup:AddInstance(window)

	-- Soft drop shadow behind the window
	local shadowScale = 1.12
	local shadow = Utilities.create("ImageLabel", {
		Name = "Shadow",
		BackgroundTransparency = 1,
		Image = SHADOW_ASSET,
		ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 0.55,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(10, 10, 118, 118),
		SliceScale = 0.8,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1 * shadowScale, 40, 1 * shadowScale, 40),
		ZIndex = 0,
		Parent = screenGui,
	})
	self._shadow = shadow
	self._cleanup:AddInstance(shadow)

	-- Window scale for open pop
	local windowScale = Utilities.create("UIScale", {
		Scale = 0.94,
		Parent = window,
	})
	self._windowScale = windowScale

	-- Top bar
	local topBar = Utilities.create("Frame", {
		Name = "TopBar",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 70),
		Position = UDim2.fromOffset(0, 0),
		Parent = window,
	})
	self._topBar = topBar

	-- Logo mark
	local logoMark = Utilities.create("Frame", {
		Name = "LogoMark",
		BackgroundColor3 = theme.Accent,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(20, 0.5),
		Size = UDim2.fromOffset(34, 34),
		BorderSizePixel = 0,
		Parent = topBar,
	})
	Utilities.corner(9, logoMark)
	local logoIcon = Utilities.create("Frame", {
		Name = "LogoIcon",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(20, 20),
		Parent = logoMark,
	})
	Icon.render(logoIcon, "zap", Color3.fromRGB(255, 255, 255), 18)

	local titleHolder = Utilities.create("Frame", {
		Name = "TitleHolder",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(64, 0),
		Size = UDim2.new(0, 200, 1, 0),
		Parent = topBar,
	})
	local title = Utilities.create("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Font = theme.FontBold,
		TextSize = 16,
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = options.Name or options.LoadingTitle or "Purp",
		Size = UDim2.new(1, 0, 0, 18),
		Position = UDim2.fromOffset(0, 14),
		Parent = titleHolder,
	})
	local subtitle = Utilities.create("TextLabel", {
		Name = "Subtitle",
		BackgroundTransparency = 1,
		Font = theme.Font,
		TextSize = 12,
		TextColor3 = theme.SecondaryText,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = options.LoadingSubtitle or options.Subtitle or "Modern UI Library",
		Size = UDim2.new(1, 0, 0, 14),
		Position = UDim2.fromOffset(0, 34),
		Parent = titleHolder,
	})

	-- Controls (minimize / close) on the right
	local controls = Utilities.create("Frame", {
		Name = "Controls",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0.5, 0),
		Size = UDim2.fromOffset(76, 32),
		Parent = topBar,
	})
	Utilities.create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 8),
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = controls,
	})

	local minButton = self:_makeWindowButton(controls, "minus", 1, function()
		self:Minimize()
	end, {
		Hover = theme.ElementHover,
		IconHover = theme.Text,
	})
	local closeButton = self:_makeWindowButton(controls, "x", 2, function()
		self:Destroy()
	end, {
		Hover = Color3.fromRGB(90, 40, 48),
		IconHover = Color3.fromRGB(255, 220, 222),
	})
	self._closeButton = closeButton
	self._minButton = minButton

	-- Drag handle covers the title bar except controls
	local dragHandle = Utilities.create("TextButton", {
		Name = "DragHandle",
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, -180, 1, 0),
		Position = UDim2.fromOffset(0, 0),
		ZIndex = 2,
		Parent = topBar,
	})
	self._dragHandle = dragHandle
	self:_setupDrag(dragHandle)

	-- Body: sidebar + content below the top bar
	local body = Utilities.create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(10, 78),
		Size = UDim2.new(1, -20, 1, -88),
		Parent = window,
	})
	self._body = body

	-- Compute adaptive layout. Narrow screens collapse the sidebar to an
	-- icon-only rail; wide screens get the full 260px sidebar.
	local sidebarWidth, compact = self:_computeSidebarWidth()

	local sidebar = Sidebar.new(body, self._context)
	sidebar.Instance.Size = UDim2.new(0, sidebarWidth, 1, 0)
	sidebar:SetCompact(compact)
	self._sidebar = sidebar

	local content = Utilities.create("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, sidebarWidth + 10, 0, 0),
		Size = UDim2.new(1, -(sidebarWidth + 10), 1, 0),
		Parent = body,
	})
	self._content = content

	-- Recompute layout when the viewport changes (mobile rotation, resize).
	local camera = workspace.CurrentCamera
	if camera then
		pcall(function()
			self._cleanup:AddConnection(
				camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
					self:_relayout()
				end)
			)
		end)
	end

	-- Offscreen cache for inactive tab pages so they don't take layout space
	local pageCache = Utilities.create("Folder", {
		Name = "PageCache",
		Parent = screenGui,
	})
	self._pageCache = pageCache

	sidebar:OnSelect(function(tab)
		self:SelectTab(tab)
	end)

	self._cleanup:AddConnection(Theme.changed():Connect(function(newTheme)
		self:_applyTheme(newTheme)
	end))

	-- Optional keybind to toggle
	if options.Keybind then
		self:SetKeybind(options.Keybind, "Toggle")
	end

	-- Global keybind listener (toggles window visibility when Keybind is set)
	self._cleanup:AddConnection(UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if not self._keybind then
			return
		end
		if typeof(self._keybind) == "EnumItem" and input.KeyCode == self._keybind then
			self:Toggle()
		end
	end))

	-- Animate open
	task.defer(function()
		if self._closed then return end
		Animation.parallel({
			{ window, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { GroupTransparency = 0 } },
			{ windowScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 } },
			{ shadow, TweenInfo.new(0.3), { ImageTransparency = 0.62 } },
		})
	end)

	return self
end

function Window:_computeSize()
	local camera = workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local width = math.clamp(viewport.X - 80, 420, 1180)
	local height = math.clamp(viewport.Y - 120, 520, 720)
	return UDim2.fromOffset(width, height)
end

-- Returns (sidebarWidth, compact). On narrow screens the sidebar becomes an
-- icon-only rail so the content area still has room.
function Window:_computeSidebarWidth()
	local camera = workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local width = math.clamp(viewport.X - 80, 420, 1180)
	if width < 640 or Utilities.isMobile() then
		return 72, true
	end
	return 260, false
end

function Window:_relayout()
	if self._closed then return end
	local sidebarWidth, compact = self:_computeSidebarWidth()
	self._sidebar.Instance.Size = UDim2.new(0, sidebarWidth, 1, 0)
	self._sidebar:SetCompact(compact)
	self._content.Position = UDim2.new(0, sidebarWidth + 10, 0, 0)
	self._content.Size = UDim2.new(1, -(sidebarWidth + 10), 1, 0)
end

function Window:_makeWindowButton(parent, iconName, layoutOrder, callback, opts)
	opts = opts or {}
	local theme = Theme.get()
	local normalColor = theme.Element
	local hoverColor = opts.Hover or theme.ElementHover
	local normalIcon = theme.SecondaryText
	local hoverIcon = opts.IconHover or theme.Text

	local button = Utilities.create("TextButton", {
		Name = "Button_" .. iconName,
		BackgroundColor3 = normalColor,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(32, 32),
		LayoutOrder = layoutOrder,
		Text = "",
		Parent = parent,
	})
	Utilities.corner(8, button)
	local iconHolder = Utilities.create("Frame", {
		Name = "Icon",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(16, 16),
		Parent = button,
	})
	Icon.render(iconHolder, iconName, normalIcon, 16)

	for _, c in ipairs(Common.hover(button, {
		Object = button,
		Normal = normalColor,
		Hover = hoverColor,
		OnEnter = function()
			Icon.render(iconHolder, iconName, hoverIcon, 16)
		end,
		OnLeave = function()
			Icon.render(iconHolder, iconName, normalIcon, 16)
		end,
	})) do
		self._cleanup:AddConnection(c)
	end
	self._cleanup:AddConnection(button.MouseButton1Click:Connect(function()
		if callback then callback() end
	end))
	return button
end

function Window:_setupDrag(handle)
	local dragging = false
	local dragStart
	local windowStart

	self._cleanup:AddConnection(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			windowStart = self._window.Position
		end
	end))

	self._cleanup:AddConnection(handle.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	self._cleanup:AddConnection(UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			self._window.Position = UDim2.new(
				windowStart.X.Scale,
				windowStart.X.Offset + delta.X,
				windowStart.Y.Scale,
				windowStart.Y.Offset + delta.Y
			)
		end
	end))
end

function Window:CreateTab(name, icon, subtitle)
	local tabData = {
		name = name,
		icon = icon,
		subtitle = subtitle,
	}
	tabData.page = Tab.new(self._content, {
		Name = name,
		Icon = icon,
		Subtitle = subtitle,
	}, self._context)
	tabData.page.Instance.Parent = self._pageCache
	tabData.sidebarEntry = self._sidebar:AddTab(tabData)
	table.insert(self._tabs, tabData)
	if not self._activeTab then
		self:SelectTab(tabData)
	end
	return tabData.page
end

function Window:SelectTab(target)
	-- Accept either an internal tabData table, a Page instance, or a name.
	local tabData
	if type(target) == "string" then
		for _, t in ipairs(self._tabs) do
			if t.name == target then tabData = t; break end
		end
	elseif type(target) == "table" then
		if target.page then
			tabData = target
		else
			for _, t in ipairs(self._tabs) do
				if t.page == target then tabData = t; break end
			end
		end
	end
	if not tabData or self._activeTab == tabData then
		return
	end
	if self._activeTab then
		self._activeTab.page:SetVisible(false)
		self._activeTab.page.Instance.Parent = self._pageCache
	end
	self._activeTab = tabData
	tabData.page.Instance.Parent = self._content
	tabData.page:SetVisible(true)
	self._sidebar:SetActive(tabData)
end

function Window:SetKeybind(key, mode)
	self._keybind = Utilities.findEnumKeyCode(key) or key
	self._keybindMode = mode or "Toggle"
end

function Window:Toggle()
	if self._closed then return end
	if self._window.Visible then
		self:SetVisible(false)
	else
		self:SetVisible(true)
	end
end

function Window:SetVisible(visible)
	if self._closed then return end
	self._window.Visible = true
	self._shadow.Visible = true
	local targetTransparency = visible and 0 or 1
	local targetScale = visible and 1 or 0.96
	Animation.tween(self._window, TweenInfo.new(0.18), {
		GroupTransparency = targetTransparency,
	})
	Animation.tween(self._windowScale, TweenInfo.new(0.2, Enum.EasingStyle.Back,
		visible and Enum.EasingDirection.Out or Enum.EasingDirection.In), {
		Scale = targetScale,
	})
	if not visible then
		task.delay(0.2, function()
			if not self._closed then
				self._window.Visible = false
				self._shadow.Visible = false
			end
		end)
	end
end

function Window:Minimize()
	-- Collapse the window to just the top bar.
	self._minimized = not self._minimized
	local body = self._body
	if self._minimized then
		Animation.tween(self._window, TweenInfo.new(0.25, Enum.EasingStyle.Quint), {
			Size = UDim2.fromOffset(self._window.AbsoluteSize.X, 70),
		})
		body.Visible = false
	else
		local target = self:_computeSize()
		Animation.tween(self._window, TweenInfo.new(0.25, Enum.EasingStyle.Quint), {
			Size = target,
		})
		body.Visible = true
	end
end

function Window:Notify(options)
	return Notification.Notify(options)
end

function Window:_applyTheme(theme)
	self._window.BackgroundColor3 = theme.WindowBackground
	self._shadow.ImageColor3 = Color3.new(0, 0, 0)
end

function Window:Destroy()
	if self._closed then return end
	self._closed = true
	-- Animate out then destroy everything.
	Animation.tween(self._window, TweenInfo.new(0.18), { GroupTransparency = 1 })
	Animation.tween(self._shadow, TweenInfo.new(0.18), { ImageTransparency = 1 })
	task.wait(0.2)
	for _, tabData in ipairs(self._tabs) do
		if tabData.page.Destroy then
			tabData.page:Destroy()
		end
	end
	table.clear(self._tabs)
	self._sidebar:Destroy()
	self._cleanup:Destroy()
	if self._config then
		self._config:Destroy()
	end
end

return Window

end
__PURP_MODULES["init"] = function(__purp_require)
-- Purp - Modern Roblox UI Library
-- Entry point. Build produces a single loadstring-ready file that returns
-- this table.
--
--    local Purp = loadstring(readfile("purplib.lua"))()
--    local Window = Purp:CreateWindow({ Name = "Purp" })
--    local Tab = Window:CreateTab("Home", "home")
--    local Section = Tab:CreateSection("General")
--    Section:CreateToggle({ Name = "Enabled", Callback = print })

local Utilities = __purp_require("Core/Utilities")
local Theme = __purp_require("Core/Theme")
local Notification = __purp_require("Core/Notification")
local Window = __purp_require("Window/Window")
local Icon = __purp_require("Core/Icon")

local Purp = {}
Purp.__index = Purp
Purp.Version = "1.0.0"
Purp.Name = "Purp"

-- Expose theming
Purp.Theme = Theme
Purp.Flags = {}

-- Set the active theme. Accepts "Dark", a theme name string, or a table of
-- overrides.
function Purp:SetTheme(theme)
	Theme.set(theme)
end

function Purp:GetTheme()
	return Theme.get()
end

-- Create the main window. Options:
--   Name              Window title (default "Purp")
--   LoadingTitle      Alias for Name
--   LoadingSubtitle   Subtitle shown under the title
--   Subtitle          Alias for LoadingSubtitle
--   Keybind           KeyCode/name that toggles window visibility
--   ConfigurationSaving = { Enabled = true, FileName = "...", Folder = "..." }
function Purp:CreateWindow(options)
	options = options or {}
	return Window.new(self, options)
end

-- Fire a notification. Options:
--   Title     string
--   Content   string
--   Type      "Success" | "Error" | "Warning" | "Info"
--   Duration  seconds (0 = sticky)
--   Position  "TopRight" (default) | "TopLeft" | "BottomRight" | "BottomLeft"
function Purp:Notify(options)
	return Notification.Notify(options)
end

-- Convenience helper: list the names of every built-in Lucide icon.
function Purp:Icons()
	return Icon.list()
end

-- Convenience helper to check whether a named icon exists.
function Purp:HasIcon(name)
	return Icon.has(name)
end

-- Destroy any active Purp windows (not normally needed; call Window:Destroy).
function Purp:Destroy()
	-- No global state beyond what windows own; this is a hook for future use.
end

return Purp

end

return __purp_require("init")
end)()
