-- Tall system card: About, Hardware, and a NixOS ASCII mark.

local card = require("components.widgets.card")

local function system()
	return riced.plugins("system")
end

local function duration(seconds)
	if type(seconds) ~= "number" then
		return "unknown"
	end
	local days = math.floor(seconds / 86400)
	local hours = math.floor(seconds % 86400 / 3600)
	local minutes = math.floor(seconds % 3600 / 60)
	if days > 0 then
		return string.format("%dd %dh", days, hours)
	elseif hours > 0 then
		return string.format("%dh %dm", hours, minutes)
	end
	return string.format("%dm", minutes)
end

local function ratio(used, total)
	if type(used) ~= "number" or type(total) ~= "number" or total <= 0 then
		return 0
	end
	return math.min(math.max(used / total, 0), 1)
end

local HISTORY = 60
local history = { cpu = {}, gpu = {}, ram = {} }

-- The system store only holds current values, so keep a short rolling window here.
local function sample()
	local store = system()
	if not store then
		return
	end
	local values = {
		cpu = store.cpu and ratio(store.cpu.usage, 100) or 0,
		gpu = store.gpus and store.gpus[1] and ratio(store.gpus[1].busy, 100) or 0,
		ram = store.memory and ratio(store.memory.used, store.memory.total) or 0,
	}
	for key, value in pairs(values) do
		local series = history[key]
		-- shortcut: seed a flat line, drop once the store exposes real history.
		if #series == 0 then
			for _ = 1, HISTORY do
				series[#series + 1] = value
			end
		else
			series[#series + 1] = value
			if #series > HISTORY then
				table.remove(series, 1)
			end
		end
	end
end

local function graph(key, color, width)
	local w = math.max(width - card.px(20), 1)
	local h = card.px(28)
	local shapes = {
		{ type = "rect", x = 0, y = 0, width = w, height = h, color = iced.opacity(theme.text, 8) },
	}
	for i = 1, 3 do
		local y = h * i / 4
		shapes[#shapes + 1] = {
			type = "line",
			from = { x = 0, y = y },
			to = { x = w, y = y },
			color = iced.opacity(theme.text, 10),
			width = 1,
		}
	end
	local points = {}
	for i, value in ipairs(history[key]) do
		points[#points + 1] = { x = (i - 1) / (HISTORY - 1) * w, y = h - 1 - value * (h - 2) }
	end
	if #points > 1 then
		local area = { { x = 0, y = h } }
		for _, point in ipairs(points) do
			area[#area + 1] = point
		end
		area[#area + 1] = { x = points[#points].x, y = h }
		shapes[#shapes + 1] = { type = "path", points = area, color = iced.opacity(color, 35), fill = true }
		shapes[#shapes + 1] = { type = "path", points = points, color = color, width = card.px(2) }
	end
	return iced.canvas(shapes, { width = w, height = h })
end

local function field(name, value)
	return iced.row({
		iced.text(name, { width = card.px(80), size = card.px(12), color = theme.secondary }),
		iced.text(value, { width = iced.Length.fill, size = card.px(12), wrap = "word_or_glyph" }),
	}, { spacing = card.px(6) })
end

local function section(title)
	return iced.text(title, { size = card.px(13), color = theme.primary, font = { weight = "bold" } })
end

local function metric(title, detail, key, color, width)
	return iced.column({
		iced.text(title, { size = card.px(12), color = theme.secondary, font = { weight = "bold" } }),
		iced.text(detail, { size = card.px(11), color = theme.secondary, wrap = "word_or_glyph" }),
		graph(key, color, width),
	}, { width = iced.Length.fill, spacing = card.px(3) })
end

local function hardware(entry, width, height)
	local store = system()
	local host, cpu, memory, gpus = {}, {}, {}, {}
	if store then
		host = store.host or host
		cpu = store.cpu or cpu
		memory = store.memory or memory
		gpus = store.gpus or gpus
	end
	local gpu = gpus[1] or {}
	local os = string.format("%s %s", host.os or "", host.version or ""):gsub("%s+$", "")
	if os == "" then
		os = "unknown"
	end
	local content = {
		section("About"),
		field("Host", host.name or "unknown"),
		field("OS", os),
		field("Kernel", host.kernel or "unknown"),
		field("Uptime", duration(host.uptime)),
		field("Processes", tostring(store and store.processes or "unknown")),
		iced.rule(),
		section("Hardware"),
		metric(
			"CPU",
			string.format(
				"%s · %.2f GHz · %d cores",
				card.percent(cpu.usage),
				(cpu.frequency or 0) / 1000,
				cpu.cores or 0
			),
			"cpu",
			theme.primary,
			width
		),
		metric(
			"GPU",
			string.format(
				"%s%s",
				gpu.name or "no GPU",
				gpu.busy and string.format(" · %s", card.percent(gpu.busy)) or ""
			),
			"gpu",
			theme.success,
			width
		),
		metric(
			"RAM",
			string.format("%.1f GB / %.1f GB", card.gib(memory.used), card.gib(memory.total)),
			"ram",
			theme.secondary,
			width
		),
		iced.rule(),
	}
	return card.card(entry, width, height, content)
end

return {
	id = "hardware",
	label = "System",
	icon = "monitor",
	width = 450,
	height = 500,
	view = hardware,
	sample = sample,
}
