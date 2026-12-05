hl.curve("easeOutQuart", { type = "bezier", points = { { 0.25, 1 }, { 0.5, 1 } } })

hl.animation({
	leaf = "workspaces",
	enabled = true,
	speed = 2,
	bezier = "easeOutQuart",
	style = "slidefade",
})

hl.animation({
	leaf = "specialWorkspace",
	enabled = true,
	speed = 4,
	bezier = "easeOutQuart",
	style = "slidefadevert 25%",
})

hl.animation({
	leaf = "windows",
	enabled = true,
	speed = 4,
	bezier = "easeOutQuart",
	style = "popin 75%",
})

hl.animation({
	leaf = "fade",
	enabled = true,
	speed = 2,
	bezier = "linear",
})
