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
