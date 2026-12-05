-- Desktop widget gallery: a grid of live widget previews. Press one to drag
-- it onto the desktop; right-click a placed widget there to remove it.

local desktop = require("components.desktop_widgets")
local chrome = require("components.widgets.card")

local CARD_SIZE = 190
local PADDING = 4
local SPACING = 8

local SIZE_MIN = 60
local SIZE_MAX = 1200
local SIZE_STEP = 10

local presets = {}
for _, entry in ipairs(desktop.catalog) do
	presets[entry.id] = entry
end

-- Each tile is a square card with a proportionally scaled model of the widget
-- inside: the widget is laid out at scaled metrics so it keeps its shape.
local function card(entry, hovered)
	local fit = CARD_SIZE - PADDING * 2
	local scale = math.min(fit / entry.width, fit / entry.height)
	local model = chrome.scoped(scale, function()
		return entry.view(entry, entry.width * scale, entry.height * scale)
	end)
	return iced.mouse_area(
		iced.container(model, {
			width = CARD_SIZE,
			height = CARD_SIZE,
			align_x = "center",
			align_y = "center",
			clip = true,
			padding = PADDING,
			style = {
				background = theme.background,
				border = {
					width = hovered and 2 or 0,
					color = theme.primary,
					radius = hovered and 14 or 0,
				},
			},
			transition = iced.transition("widget"),
		}),
		{
			on_press = { event = "widgets:add", args = { id = entry.id } },
		}
	)
end

-- One horizontal list_view per row: its render state gives each tile `self.hovered`.
local function row(entries, index)
	return iced.list_view(entries, {
		id = "widgets-row-" .. index,
		key = "id",
		direction = "horizontal",
		spacing = SPACING,
		render = function(entry, _, self)
			return card(entry, self.hovered)
		end,
	})
end

local function grid(entries)
	return iced.responsive(function(size)
		local columns = math.max(1, math.floor((size.width + SPACING) / (CARD_SIZE + SPACING)))
		local rows = {}
		for first = 1, #entries, columns do
			local slice = {}
			for i = first, math.min(first + columns - 1, #entries) do
				slice[#slice + 1] = entries[i]
			end
			rows[#rows + 1] = row(slice, #rows + 1)
		end
		return iced.container(
			iced.column(rows, { spacing = SPACING, align_x = "center" }),
			{ width = iced.Length.fill, align_x = "center" }
		)
	end, { width = iced.Length.fill })
end

-- One placed widget: a live width and height slider. The sliders apply on
-- change and desktop_widgets persists the list on release.
local function dimension(widget, index, key, label)
	local width, height = desktop.size(widget)
	local value = key == "width" and width or height
	return iced.row({
		iced.text(label, { width = 56, size = 12, color = theme.secondary }),
		iced.slider(nil, {
			width = iced.Length.fill,
			min = SIZE_MIN,
			max = SIZE_MAX,
			step = SIZE_STEP,
			value = value,
			on_change = string.format("widgets:resize:%s:%d", key, index),
			on_release = "widgets:resize:save",
		}),
		iced.text(tostring(math.floor(value)), {
			width = 48,
			size = 12,
			align_x = "right",
			color = theme.text,
		}),
	}, { width = iced.Length.fill, spacing = 8, align_y = "center" })
end

local function placed(widget, index)
	local preset = widget.id and presets[widget.id]
	local title = preset and (preset.label or preset.id) or widget.id or widget.color or "widget"
	return iced.container(
		iced.column({
			iced.text(title, { size = 14, color = theme.text, font = { weight = "bold" } }),
			dimension(widget, index, "width", "Width"),
			dimension(widget, index, "height", "Height"),
		}, { width = iced.Length.fill, spacing = 4 }),
		{
			width = iced.Length.fill,
			padding = 8,
			style = {
				background = iced.opacity(theme.background, 40),
				border = { color = iced.opacity(theme.text, 15), width = 1, radius = 4 },
			},
		}
	)
end

iced.define("widgets", function()
	local page = {}

	function page:view(props)
		local entries = desktop.list()
		local rows = {}
		for index, widget in ipairs(entries) do
			if type(widget) == "table" then
				rows[#rows + 1] = placed(widget, index)
			end
		end

		local children = {
			iced.text("Desktop widgets", { size = 20, font = { weight = "bold" } }),
			iced.text("Press a widget to place it on the desktop. Right-click one there to remove it.", {
				size = 12,
				color = theme.secondary,
				wrap = "word_or_glyph",
			}),
			grid(desktop.catalog),
			iced.rule(),
			iced.text(string.format("Placed widgets (%d)", #entries), {
				size = 16,
				font = { weight = "bold" },
			}),
		}
		if #rows > 0 then
			children[#children + 1] = iced.column(rows, {
				width = iced.Length.fill,
				spacing = 8,
			})
		else
			children[#children + 1] = iced.text("No widgets placed yet.", {
				size = 12,
				color = theme.secondary,
			})
		end

		return iced.scrollable(
			iced.column(children, {
				width = iced.Length.fill,
				spacing = 10,
			}),
			{
				width = iced.Length.fill,
				height = iced.Length.fill,
			}
		)
	end

	return page
end)
