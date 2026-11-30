-- Desktop widget gallery: a grid of live widget previews. Press one to drag
-- it onto the desktop; right-click a placed widget there to remove it.

local desktop = require("components.desktop_widgets")
local chrome = require("components.widgets.card")

local COLUMNS = 3
local CARD_SIZE = 190
local PADDING = 4
local SPACING = 8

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
				},
			},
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
	local rows = {}
	for first = 1, #entries, COLUMNS do
		local slice = {}
		for i = first, math.min(first + COLUMNS - 1, #entries) do
			slice[#slice + 1] = entries[i]
		end
		rows[#rows + 1] = row(slice, #rows + 1)
	end
	return iced.container(
		iced.column(rows, { spacing = SPACING, align_x = "center" }),
		{ width = iced.Length.fill, align_x = "center" }
	)
end

iced.define("widgets", function()
	local page = {}

	function page:view(props)
		return iced.scrollable(
			iced.column({
				iced.text("Desktop widgets", { size = 20, font = { weight = "bold" } }),
				iced.text("Press a widget to place it on the desktop. Right-click one there to remove it.", {
					size = 12,
					color = theme.secondary,
					wrap = "word_or_glyph",
				}),
				grid(desktop.catalog),
				iced.rule(),
				iced.text(string.format("%d placed", #desktop.list()), {
					size = 12,
					color = theme.secondary,
				}),
			}, {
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
