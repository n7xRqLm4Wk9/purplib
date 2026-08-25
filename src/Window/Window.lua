-- Window/Window.lua
-- The main Purp window. Owns the top bar (logo, minimize, close), the
-- sidebar, and the content area. Tabs are created via :CreateTab. The window
-- is draggable from the top bar, supports a keybind toggle, minimize and
-- destroy.

local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local Utilities = require("Core/Utilities")
local Theme = require("Core/Theme")
local Animation = require("Core/Animation")
local Icon = require("Core/Icon")
local Common = require("Components/Common")
local Sidebar = require("Window/Sidebar")
local Tab = require("Tabs/Tab")
local Configuration = require("Core/Configuration")
local Notification = require("Core/Notification")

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
