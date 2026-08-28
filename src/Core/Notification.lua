-- Core/Notification.lua
-- Floating notification cards. A single container is created on first use and
-- anchored to a configurable corner. Notifications slide/fade in, stay for a
-- configurable duration, then slide/fade out and are destroyed.

local Utilities = require("Core/Utilities")
local Theme = require("Core/Theme")
local Animation = require("Core/Animation")
local Icon = require("Core/Icon")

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
