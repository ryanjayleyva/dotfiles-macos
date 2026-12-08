-- Unbind rex defaults
for _, k in ipairs({
	"cmd+t",
	"cmd+w",
	"cmd+d",
	"shift+cmd+d",
	"cmd+k",
	"cmd+n",
}) do
	rex.unbind(k)
end

-- Send literal ctrl+b to the pane
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- Manage windows
rex.bind("ctrl+b>shift+n", "client.window.new")
rex.bind("ctrl+b>shift+x", "client.window.close")
rex.bind("ctrl+b>f", "client.window.fullscreen.toggle")

-- Manage sessions
rex.bind("ctrl+b>shift+;", "session.new")
rex.bind("ctrl+b>s", "session.switch")
rex.bind("ctrl+b>n", "session.next")
rex.bind("ctrl+b>p", "session.previous")
rex.bind("ctrl+b>shift+4", "session.rename")
rex.bind("ctrl+b>d", "session.close")

-- Manage tabs (rarely used, next/previous keys are assigned to sessions)
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>shift+m", "client.tab.move_to_new_window")

-- Split panes
rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })

-- Navigate panes with h/j/k/l
rex.bind("ctrl+b>h", "pane.focus.left")
rex.bind("ctrl+b>j", "pane.focus.down")
rex.bind("ctrl+b>k", "pane.focus.up")
rex.bind("ctrl+b>l", "pane.focus.right")

-- Enter resize mode
rex.bind("ctrl+b>r", "client.mode.enter", { name = "resize" })

-- Resize panes with h/j/k/l in resize mode
rex.bind("resize/h", "pane.resize", { direction = "left" })
rex.bind("resize/l", "pane.resize", { direction = "right" })
rex.bind("resize/k", "pane.resize", { direction = "up" })
rex.bind("resize/j", "pane.resize", { direction = "down" })

-- Close the focused pane
rex.bind("ctrl+b>x", "pane.close")

-- Toggle pane zoom
rex.bind("ctrl+b>z", "pane.zoom")

-- Agent launcher
rex.bind("ctrl+a>shift+u", "launch_agent")
rex.bind("ctrl+a>shift+y", "launch_agent_pane")
rex.bind("ctrl+a>shift+b", "browse_sessions")
