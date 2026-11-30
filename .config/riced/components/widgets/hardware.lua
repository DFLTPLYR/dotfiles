-- Tall system card: About, Hardware, and a NixOS ASCII mark.

local card = require("components.widgets.card")

local NIXOS = [[                q8888,       "888888(     _8888p
               )888888,       "888888p   _888888(
                "888888_       "888888p _888888"
                 "888888p       '888888q888888"
           ________888888p________88888888888"
          _88888888888888888888888pO88888888'       q,
         )8888888888888888888888888q)888888,       q88_
        )888888888888888888888888888b"888888(    .p8888p
                  q888888"            "888888p  _p88888P
                 p888888'              "888888p_888888P
               .p88888P'                '88888\888888P
   _qqqqqqqqqqq888888P                    888)888888qqqqqqqq,
  _88888888888888888P                      "q8888888888888888,
  "8888888888888888(p                      q88888888888888888"
   """"""""8888888\88q,                  .p888888"""""""""""'
          q888888\8888q,                _p88888P
         p888888'O888888,              _888888P
       .p88888P'  Y888888,            |888888P
        Y8888P     "888888pqqqqqqqqqqqqqqqqqqqqqqqqqqqp(
         "88P       "888888p88888888888888888888888888"
          ""       _p8888888pO88888888888888888888888"
                  _8888888888q''''''''Y888888,'''''''
                 _888888888888q,       "888888,
                q888888" O888888,       "888888(
               )888888"   )888888,       "888888(
                "8888'     "888888(       "8888"
]]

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

local function field(name, value)
	return iced.row({
		iced.text(name, { width = card.px(80), size = card.px(12), color = theme.secondary }),
		iced.text(value, { width = iced.Length.fill, size = card.px(12), wrap = "word_or_glyph" }),
	}, { spacing = card.px(6) })
end

local function section(title)
	return iced.text(title, { size = card.px(13), color = theme.primary, font = { weight = "bold" } })
end

local function metric(title, detail, value)
	return iced.column({
		iced.text(title, { size = card.px(12), color = theme.secondary, font = { weight = "bold" } }),
		iced.text(detail, { size = card.px(11), color = theme.secondary, wrap = "word_or_glyph" }),
		card.meter(value),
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
			ratio(cpu.usage, 100)
		),
		metric(
			"GPU",
			string.format(
				"%s%s",
				gpu.name or "no GPU",
				gpu.busy and string.format(" · %s", card.percent(gpu.busy)) or ""
			),
			ratio(gpu.busy, 100)
		),
		metric(
			"RAM",
			string.format("%s / %s", card.gib(memory.used), card.gib(memory.total)),
			ratio(memory.used, memory.total)
		),
		iced.rule(),
		section("NixOS"),
		iced.text(NIXOS, { size = card.px(12), color = theme.primary, font = "monospace", wrap = "none" }),
	}
	return card.card(entry, width, height, content)
end

return {
	id = "hardware",
	label = "System",
	icon = "monitor",
	width = 500,
	height = 800,
	view = hardware,
}
