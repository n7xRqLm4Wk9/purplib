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

local Utilities = require("Core/Utilities")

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
