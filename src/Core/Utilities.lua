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
