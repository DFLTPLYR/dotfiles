-- Shared chrome for desktop widget cards: layout, typography and the frame.

local lucide = require("extensions.lucide.lucide")

local GIB = 1024 * 1024 * 1024

local card = { scale = 1 }

-- Sizes are authored for the desktop card; previews multiply them by card.scale.
local function px(value)
	return math.max(math.floor(value * card.scale + 0.5), 1)
end

card.px = px

-- Builds a widget with every card size scaled, then restores the desktop scale.
function card.scoped(scale, build)
	local previous = card.scale
	card.scale = scale
	local ok, result = pcall(build)
	card.scale = previous
	if not ok then
		error(result, 0)
	end
	return result
end

-- Plain iced.icon keeps repeated widget instances from colliding on ids.
function card.icon(name, color)
	return lucide.icon(name, { size = px(16), color = color or theme.primary }, iced.text(" ", { size = px(16) }))
end

function card.clamp(value, low, high)
	return math.min(math.max(value, low), high)
end

function card.gib(value)
	return (value or 0) / GIB
end

function card.percent(value)
	return string.format("%.0f%%", value or 0)
end

function card.big(text, size)
	return iced.text(text, { size = px(size or 26), color = theme.text, font = { weight = "bold" } })
end

function card.note(text)
	return iced.text(text, { size = px(11), color = theme.secondary, wrap = "word_or_glyph" })
end

function card.placeholder(text)
	return iced.text(text, { size = px(12), color = theme.secondary, wrap = "word_or_glyph" })
end

function card.meter(value)
	return iced.progress_bar(nil, { value = card.clamp(value or 0, 0, 1), girth = px(4), width = iced.Length.fill })
end

---@param entry table Widget metadata; supplies label and icon.
---@param width number
---@param height number
---@param content iced.Element|iced.Element[]
---@param icon_name? string Overrides the entry icon.
function card.card(entry, width, height, content, icon_name)
	if type(content) == "table" and type(content.kind) == "string" then
		content = { content }
	end
	local children = {
		iced.row({
			card.icon(icon_name or entry.icon),
			iced.text(entry.label, { size = px(12), color = theme.secondary, font = { weight = "bold" } }),
			iced.container(iced.space(), { width = iced.Length.fill }),
		}, { width = iced.Length.fill, spacing = px(6), align_y = "center" }),
	}
	for _, child in ipairs(content) do
		children[#children + 1] = child
	end
	return iced.container(
		iced.column(children, { width = iced.Length.fill, height = iced.Length.fill, spacing = px(6) }),
		{
			width = width,
			height = height,
			padding = px(10),
			clip = true,
			style = {
				background = iced.opacity(theme.background, 88),
				border = { color = iced.opacity(theme.text, 20), width = 1, radius = px(8) },
				shadow = { color = iced.opacity(theme.background, 80), offset = { x = px(2), y = px(2) }, blur = px(6) },
			},
			transition = iced.transition("widget"),
		}
	)
end

return card
