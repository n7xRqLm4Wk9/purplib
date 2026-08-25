-- Tabs/Section.lua
-- A rounded dark card with a semibold title and stacked controls inside.
-- Sections use a UIListLayout; every component sets its LayoutOrder based on
-- an internal counter so the order matches the call order.

local Utilities = require("Core/Utilities")
local Theme = require("Core/Theme")
local Animation = require("Core/Animation")
local Common = require("Components/Common")

local Button = require("Components/Button")
local Toggle = require("Components/Toggle")
local Slider = require("Components/Slider")
local Dropdown = require("Components/Dropdown")
local Input = require("Components/Input")
local Label = require("Components/Label")
local Paragraph = require("Components/Paragraph")
local Keybind = require("Components/Keybind")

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
