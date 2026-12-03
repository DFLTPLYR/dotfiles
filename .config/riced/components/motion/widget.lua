iced.define("widget", function()
	return {
		duration = 180,
		spring = "smooth",
		change = {
			duration = 180,
			props = {
				"width",
				"height",
				"background",
				"text_color",
				"border",
				"shadow",
			},
		},
	}
end)
