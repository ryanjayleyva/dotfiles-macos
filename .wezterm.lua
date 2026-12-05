local wezterm = require("wezterm")
local act = wezterm.action

local RESIZE_STEP = 5 -- Set cells per resize keypress

-- Show workspaces sorted, mark the current one
local show_workspace_switcher = wezterm.action_callback(function(window, pane)
	local current_workspace = window:active_workspace()
	local choices = {}
	local workspace_names = wezterm.mux.get_workspace_names()
	table.sort(workspace_names)

	for _, workspace_name in ipairs(workspace_names) do
		local is_current = workspace_name == current_workspace
		local text_color = is_current and "#dbaeaf" or "#9cbeba"

		table.insert(choices, {
			id = workspace_name,
			label = wezterm.format({
				{ Foreground = { Color = text_color } },
				{ Attribute = { Intensity = is_current and "Bold" or "Normal" } },
				{ Text = is_current and ("● " .. workspace_name) or workspace_name },
			}),
		})
	end

	window:perform_action(
		act.InputSelector({
			title = "Workspaces",
			description = "Enter = switch, / = filter, Esc = cancel",
			fuzzy = true,
			fuzzy_description = wezterm.format({
				{ Foreground = { Color = "#75a894" } },
				{ Attribute = { Intensity = "Bold" } },
				{ Text = "RJ Leyva Dev Workspaces: " },
			}),
			choices = choices,
			action = wezterm.action_callback(function(inner_window, inner_pane, workspace_id)
				if workspace_id then
					inner_window:perform_action(act.SwitchToWorkspace({ name = workspace_id }), inner_pane)
				end
			end),
		}),
		pane
	)
end)

local config = {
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
		foreground = "#d3cdca",
		background = "#181818",

		cursor_bg = "#d7bebd",
		cursor_fg = "#181818",
		cursor_border = "#d7bebd",
		compose_cursor = "#caa2ca",

		selection_fg = "#d3cdca",
		selection_bg = "#2c2c2c",

		scrollbar_thumb = "#2c2c2c",
		split = "#181818",

		ansi = {
			"#040406",
			"#dbaeaf",
			"#babca7",
			"#dcb2ac",
			"#9cbeba",
			"#ccb6bf",
			"#75a894",
			"#818783",
		},

		brights = {
			"#1e1d24",
			"#d7bebd",
			"#dbd4c9",
			"#dbbfaf",
			"#b3c2c9",
			"#cac1c7",
			"#b5c4b8",
			"#d3cdca",
		},
	},

	-- Set leader to Ctrl-b
	leader = {
		key = "b",
		mods = "CTRL",
		timeout_milliseconds = 1000,
	},

	keys = {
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

		-- Enter resize mode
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

		-- Create workspace
		{
			key = "n",
			mods = "LEADER",
			action = act.PromptInputLine({
				description = "New workspace name",
				action = wezterm.action_callback(function(window, pane, new_workspace_name)
					local is_cancelled_or_empty = not new_workspace_name or new_workspace_name == ""
					if is_cancelled_or_empty then
						return
					end

					window:perform_action(act.SwitchToWorkspace({ name = new_workspace_name }), pane)
				end),
			}),
		},

		-- Switch workspaces
		{
			key = "w",
			mods = "LEADER",
			action = show_workspace_switcher,
		},

		-- Rename workspace
		{
			key = "$",
			mods = "LEADER",
			action = act.PromptInputLine({
				description = "Rename workspace",
				action = wezterm.action_callback(function(window, _, new_workspace_name)
					local is_cancelled_or_empty = not new_workspace_name or new_workspace_name == ""
					if is_cancelled_or_empty then
						return
					end

					wezterm.mux.rename_workspace(window:active_workspace(), new_workspace_name)
				end),
			}),
		},
	},

	key_tables = {
		resize_pane = {
			{ key = "h", action = act.AdjustPaneSize({ "Left", RESIZE_STEP }) },
			{ key = "j", action = act.AdjustPaneSize({ "Down", RESIZE_STEP }) },
			{ key = "k", action = act.AdjustPaneSize({ "Up", RESIZE_STEP }) },
			{ key = "l", action = act.AdjustPaneSize({ "Right", RESIZE_STEP }) },

			{ key = "Escape", action = "PopKeyTable" },
			{ key = "Enter", action = "PopKeyTable" },
		},
	},
}

-- Bind numbered workspaces 0-9
for workspace_number = 0, 9 do
	local workspace_name = tostring(workspace_number)

	table.insert(config.keys, {
		key = workspace_name,
		mods = "LEADER",
		action = act.SwitchToWorkspace({ name = workspace_name }),
	})
end

return config
