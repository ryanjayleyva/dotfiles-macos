vim.pack.add({
	{ src = 'https://github.com/mason-org/mason.nvim' },
	{ src = 'https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim' },
})

-- LSPs, formatters and dlv come from mise (~/.config/mise/config.toml)
local tools = {
	'codelldb', -- vsix archive with a custom launcher
	'js-debug-adapter', -- tarball run through a Node wrapper
}

-- Append so mise and Homebrew win over Mason copies of the same executable
require('mason').setup({ PATH = 'append' })

require('mason-tool-installer').setup({
	ensure_installed = tools,
	run_on_start = true,
})
