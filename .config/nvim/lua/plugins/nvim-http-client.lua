vim.pack.add({
	{ src = 'https://github.com/heilgar/nvim-http-client' },
})

require('http_client').setup({
	-- Default configuration (works out of the box)
	default_env_file = '.env.json',
	request_timeout = 30000,
	split_direction = 'right',
	create_keybindings = true,
	user_agent = 'heilgar/nvim-http-client', -- Custom User-Agent header

	-- Profiling (timing metrics for requests)
	profiling = {
		enabled = true,
		show_in_response = true,
		detailed_metrics = true,
	},

	-- Use <leader>z to avoid gitsigns conflicts
	keybindings = {
		select_env_file = '<leader>zf',
		set_env = '<leader>ze',
		run_request = '<leader>zr',
		stop_request = '<leader>zx',
		toggle_verbose = '<leader>zv',
		toggle_profiling = '<leader>zp',
		dry_run = '<leader>zd',
		copy_curl = '<leader>zc',
		save_response = '<leader>zs',
		set_project_root = '<leader>zg',
		get_project_root = '<leader>zG',
	},
})

pcall(require('telescope').load_extension, 'http_client')
