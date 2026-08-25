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
