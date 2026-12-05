hl.monitor({
	output = "",
	mode = "highrr",
	position = "auto",
	scale = 1,
})

hl.config({
	general = {
		border_size = 0,
		gaps_in = 5,
		gaps_out = {
            top = 50,
            right = 10,
            bottom = 10,
            left = 10
        },
		resize_on_border = true,
		no_focus_fallback = true,
		allow_tearing = true,
		snap = { enabled = true },
		layout = "dwindle",
	},
	decoration = {
		rounding = 15,
		active_opacity = 0.9,
		inactive_opacity = 0.9,
		dim_inactive = true,
		dim_strength = 0.25,
		dim_special = 0.5,
		blur = {
			size = 15,
			passes = 2,
            ignore_opacity = true,
		},
		shadow = {
            enabled = true,
            range = 8,
            offset = { 0, 4 },
            render_power = 4,
            color = "rgba(000000A0)",
        },
	},
	misc = {
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		font_family = "CaskaydiaCove Nerd Font",
	},
	xwayland = {
		force_zero_scaling = true,
	},
	ecosystem = {
		-- I'm broke
		no_donation_nag = true,
	},
})

local success, colors = pcall(require, "hyprland.colors")

if success then
	hl.config({
		general = {
			col = {
				active_border = colors.primary,
				inactive_border = colors.background,
			},
		},
	})
end
