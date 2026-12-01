-- Unified `dusk-distilled` (dark) and `dusk-dawn` (light) WezTerm palettes.
-- Both share semantic ANSI 0-15 roles:
--   0  = bg2 surface (used for pills & fzf selection bg)
--   1  = crimson/red   2 = forest green   3 = amber/gold   4 = sky/cerulean blue
--   5  = purple        6 = teal/cyan      7 = muted fg     8 = dim grey metadata
--   9..14 = bright accents (11 = peach/burnt-orange)       15 = primary fg

local wezterm = require("wezterm")

local M = {}

M.schemes = {
	["dusk-distilled"] = {
		foreground = "#f5f7fa",
		background = "#2c2f36",
		cursor_bg = "#f5f7fa",
		cursor_fg = "#2c2f36",
		cursor_border = "#f5f7fa",
		selection_bg = "#3d434f",
		selection_fg = "#f5f7fa",
		split = "#687282",
		ansi = {
			"#1e2127", -- 0  black (deep recessed pill & fzf selection surface below `#2c2f36`)
			"#f28891", -- 1  red (bright coral-crimson matched to amber/green contrast on `#2c2f36`)
			"#82cf8c", -- 2  green (crisp lifted forest-mint on `#2c2f36`)
			"#d6a465", -- 3  yellow (honey-amber)
			"#d6a465", -- 4  blue (mapped to honey-amber string/literal accent — avoids harsh blue)
			"#af86d1", -- 5  magenta (lavender)
			"#78b5b2", -- 6  cyan (pastel teal)
			"#dcdfe6", -- 7  white (crisp light metadata fg)
		},
		brights = {
			"#8b92a1", -- 8  bright black (grey)
			"#fa98a0", -- 9  bright red (vivid coral)
			"#98db9f", -- 10 bright green (bright sage)
			"#7caad9", -- 11 bright yellow (directory icon accent: Snacks steel-blue in dark)
			"#d6a465", -- 12 bright blue (honey-amber)
			"#c29de0", -- 13 bright magenta (bright lavender)
			"#8ec7c4", -- 14 bright cyan (bright teal)
			"#f5f7fa", -- 15 bright white (pure crisp alabaster fg)
		},
	},
	["dusk-dawn"] = {
		foreground = "#0b0d11",
		background = "#eceef0",
		cursor_bg = "#050608",
		cursor_fg = "#eceef0",
		cursor_border = "#050608",
		selection_bg = "#c9ced6",
		selection_fg = "#0b0d11",
		split = "#48505e",
		ansi = {
			"#d7dbe1", -- 0  black (bg2 surface for pills & fzf selection)
			"#730f20", -- 1  red (deep dark garnet for high contrast on `#eceef0`)
			"#054f1d", -- 2  green (deep emerald-pine matched to purple contrast)
			"#6e2c04", -- 3  yellow (deep burnt amber-orange for high contrast on `#eceef0`)
			"#6e2c04", -- 4  blue (mapped to deep burnt amber-orange string/literal accent)
			"#59269e", -- 5  magenta (royal purple)
			"#16686e", -- 6  cyan (deep teal)
			"#3a414d", -- 7  white (crisp slate metadata fg)
		},
		brights = {
			"#434a57", -- 8  bright black (darker high-contrast secondary grey on `#eceef0`)
			"#a3152c", -- 9  bright red (deep error red)
			"#0d5e2b", -- 10 bright green (deep emerald)
			"#3b73a8", -- 11 bright yellow (directory icon accent: Snacks steel-blue in light)
			"#6e2c04", -- 12 bright blue (deep burnt amber-orange)
			"#6f3ab8", -- 13 bright magenta (bright royal purple)
			"#1c767d", -- 14 bright cyan (bright teal)
			"#0b0d11", -- 15 bright white (crisp ink so SGR 97 stays readable on light)
		},
	},
}

M.border_colors = {
	["dusk-distilled"] = "#687282",
	["dusk-dawn"] = "#48505e",
}

function M.detect_scheme()
	local appearance = wezterm.gui and wezterm.gui.get_appearance() or "Dark"
	if appearance:find("Light") then
		return "dusk-dawn"
	end
	return "dusk-distilled"
end

function M.build_window_frame(scheme_name)
	local border_color = M.border_colors[scheme_name] or M.border_colors["dusk-distilled"]
	return {
		font = wezterm.font({ family = "Maple Mono NF", weight = "Medium" }),
		font_size = 15,
		active_titlebar_bg = "none",
		inactive_titlebar_bg = "none",
		border_left_width = "0.25cell",
		border_right_width = "0.25cell",
		border_bottom_height = "0.12cell",
		border_top_height = "0.12cell",
		border_left_color = border_color,
		border_right_color = border_color,
		border_bottom_color = border_color,
		border_top_color = border_color,
	}
end

function M.toggle_action()
	return wezterm.action_callback(function(window)
		local overrides = window:get_config_overrides() or {}
		local current = overrides.color_scheme or M.detect_scheme()
		local next_scheme = current == "dusk-dawn" and "dusk-distilled" or "dusk-dawn"
		overrides.color_scheme = next_scheme
		overrides.window_frame = M.build_window_frame(next_scheme)
		window:set_config_overrides(overrides)
	end)
end

return M
