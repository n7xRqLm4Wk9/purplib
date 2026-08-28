-- Core/Configuration.lua
-- Optional persistence layer. When a ConfigurationSaving config is supplied to
-- Purp:CreateWindow, component values are stored in memory and (when the
-- executor supports readfile/writefile/isfile) persisted as JSON under the
-- configured file name. Components call Configuration:Set / :Get with a
-- unique key; the table is written on every change (debounced).

local Utilities = require("Core/Utilities")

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
