local wezterm = require("wezterm")
local act = wezterm.action

return {
	enable_tab_bar = false,
	font_size = 18,
	font = wezterm.font_with_fallback({ "CaskaydiaMono Nerd Font" }),
	window_background_opacity = 1,
	window_decorations = "RESIZE",
	scrollback_lines = 10000,

	inactive_pane_hsb = {
		saturation = 1.0,
		brightness = 1.0,
	},

	colors = {
		foreground = "#d5d0c9",
		background = "#181818",

		cursor_bg = "#e5a1a3",
		cursor_fg = "#181818",
		cursor_border = "#e5a1a3",
		compose_cursor = "#caa2ca",

		selection_fg = "#d5d0c9",
		selection_bg = "#383838",

		scrollbar_thumb = "#383838",
		split = "#181818",

		ansi = {
			"#000000",
			"#f56e7f",
			"#bec975",
			"#f58669",
			"#42d9c5",
			"#d286b7",
			"#37cb8a",
			"#88847f",
		},

		brights = {
			"#2e2a27",
			"#e5a1a3",
			"#e8d6a7",
			"#f3b061",
			"#80c5de",
			"#c3a6cb",
			"#9ed7a8",
			"#d7c3ba",
		},
	},

	leader = {
		key = "b",
		mods = "CTRL",
		timeout_milliseconds = 1000,
	},

	keys = {
		-- Enter pane management mode
		{
			key = "b",
			mods = "LEADER|CTRL",
			action = act.SendKey({ key = "b", mods = "CTRL" }),
		},

		-- Split panes
		{
			key = "v",
			mods = "LEADER",
			action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }),
		},
		{
			key = "-",
			mods = "LEADER",
			action = act.SplitVertical({ domain = "CurrentPaneDomain" }),
		},

		-- Navigate panes
		{
			key = "h",
			mods = "LEADER",
			action = act.ActivatePaneDirection("Left"),
		},
		{
			key = "j",
			mods = "LEADER",
			action = act.ActivatePaneDirection("Down"),
		},
		{
			key = "k",
			mods = "LEADER",
			action = act.ActivatePaneDirection("Up"),
		},
		{
			key = "l",
			mods = "LEADER",
			action = act.ActivatePaneDirection("Right"),
		},

		-- Resize mode
		{
			key = "r",
			mods = "LEADER",
			action = act.ActivateKeyTable({
				name = "resize_pane",
				one_shot = false,
				timeout_milliseconds = 3000,
			}),
		},

		-- Zoom pane
		{
			key = "z",
			mods = "LEADER",
			action = act.TogglePaneZoomState,
		},

		-- Close pane
		{
			key = "x",
			mods = "LEADER",
			action = act.CloseCurrentPane({ confirm = true }),
		},
	},

	key_tables = {
		resize_pane = {
			{ key = "h", action = act.AdjustPaneSize({ "Left", 5 }) },
			{ key = "j", action = act.AdjustPaneSize({ "Down", 5 }) },
			{ key = "k", action = act.AdjustPaneSize({ "Up", 5 }) },
			{ key = "l", action = act.AdjustPaneSize({ "Right", 5 }) },

			{ key = "Escape", action = "PopKeyTable" },
			{ key = "Enter", action = "PopKeyTable" },
		},
	},
}
