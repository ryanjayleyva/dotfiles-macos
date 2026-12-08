-- Register the agent launcher actions.
--   require("plugins.rex-agent-launcher").setup(options)
-- Actions: launch_agent, launch_agent_pane, browse_sessions.
-- Options: sessions_agent ("claude" or "pi"), agents (agents file path),
-- bounds (popup { x, y, w, h }), ratio (kept width of the existing pane).

local agent_launcher = {}

-- Run the script under zsh with the PATH from the user's interactive shell.
local LOGIN_SHELL_WRAPPER = [[
# Login shells skip ~/.zshrc, so fetch PATH from an interactive shell.
interactive_path=$(sh "${1%/*}/../lib/login-path.sh" 2>/dev/null)
if [ -n "$interactive_path" ]; then
  PATH=$interactive_path
  export PATH
fi
unset interactive_path
exec zsh -l "$@"
]]

local function plugin_directory()
	local init_file = debug.getinfo(1, "S").source:gsub("^@", "")
	return init_file:match("^(.*)/init%.lua$") or "."
end

-- Find the focused terminal's directory, or nil.
-- Rex's pwd needs OSC 7, so fall back to the process cwd.
local function focused_pane_directory(block_id)
	local call_arguments = { block_id = block_id }

	local pwd_ok, pwd_result = pcall(rex.block.call, "com.superlogical.terminal", "pwd", call_arguments)
	if pwd_ok and pwd_result and pwd_result.pwd then
		return pwd_result.pwd
	end

	local process_ok, process_info = pcall(rex.block.call, "com.superlogical.terminal", "process", call_arguments)
	if not (process_ok and process_info) then
		return nil
	end

	if process_info.foreground and process_info.foreground.cwd then
		return process_info.foreground.cwd
	end

	local shell_process = process_info.ancestors and process_info.ancestors[1]
	return shell_process and shell_process.cwd
end

function agent_launcher.setup(options)
	options = options or {}

	local directory = plugin_directory()
	local picker_script = directory .. "/bin/agent-picker"
	local session_browser_script = directory .. "/bin/session-browser"
	local agents_file = options.agents or (directory .. "/agents.conf")
	local popup_bounds = options.bounds or { 0.1, 0.1, 0.8, 0.8 }
	local existing_pane_ratio = options.ratio or 0.65
	local sessions_agent = options.sessions_agent or "claude"
	local sessions_agent_title = sessions_agent == "pi" and "Pi" or "Claude Code"

	-- Run a bin/ script in the focused pane's directory.
	local function script_block_layout(context, script, ...)
		return rex.layout.block({
			flavor = "com.superlogical.terminal.shell",
			options = {
				cwd = focused_pane_directory(context.block_id),
				command = { "sh", "-c", LOGIN_SHELL_WRAPPER, "sh", script, ... },
			},
		})
	end

	-- Share one picker layout between the popup and the pane.
	local function picker_block_layout(context)
		return script_block_layout(context, picker_script, agents_file)
	end

	rex.action({
		name = "launch_agent",
		title = "Launch Agent",
		category = "Agents",

		run = function(context)
			return rex.session.new_layer({
				bounds = popup_bounds,
				focus = true,
				layout = picker_block_layout(context),
			})
		end,
	})

	rex.action({
		name = "launch_agent_pane",
		title = "Launch Agent in Pane",
		category = "Agents",

		run = function(context)
			return rex.session.new_split({
				anchor_id = context.block_id,
				direction = "horizontal",
				side = "after",
				ratio = existing_pane_ratio,
				focus = true,
				layout = picker_block_layout(context),
			})
		end,
	})

	rex.action({
		name = "browse_sessions",
		title = "Browse " .. sessions_agent_title .. " Sessions",
		category = "Agents",

		run = function(context)
			return rex.session.new_split({
				anchor_id = context.block_id,
				direction = "horizontal",
				-- Give the existing pane the same share as in launch_agent_pane.
				side = "before",
				ratio = 1 - existing_pane_ratio,
				focus = true,
				layout = script_block_layout(context, session_browser_script, "--agent", sessions_agent),
			})
		end,
	})
end

return agent_launcher
