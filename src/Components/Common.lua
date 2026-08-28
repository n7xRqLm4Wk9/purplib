-- Components/Common.lua
-- Shared building blocks used by multiple components: themed hover behavior,
-- custom subtle scrollbars, row frames, and cleanup tracking.

local Utilities = require("Core/Utilities")
local Theme = require("Core/Theme")
local Animation = require("Core/Animation")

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
