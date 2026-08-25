-- Components/Dropdown.lua
-- Rounded dark selector that opens a floating popup list. The popup is parented
-- to a shared top-level overlay (passed via context.overlay) so it is never
-- clipped by the window's CanvasGroup.


local Utilities = require("Core/Utilities")
local Theme = require("Core/Theme")
local Animation = require("Core/Animation")
local Icon = require("Core/Icon")
local Common = require("Components/Common")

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
