return {
	cmd = {
		'clangd',
		-- Index the whole project in the background for cross-file navigation
		'--background-index',
		-- Report clang-tidy checks as diagnostics
		'--clang-tidy',
		-- Show full signatures in the completion menu
		'--completion-style=detailed',
		-- Add the include a symbol needs when accepting a completion
		'--header-insertion=iwyu',
		-- Insert parameter placeholders when accepting a function completion
		'--function-arg-placeholders=true',
		-- Format with the LLVM style when no .clang-format exists
		'--fallback-style=llvm',
	},

	filetypes = {
		'c',
		'cpp',
		'cuda',
		'objc',
		'objcpp',
	},

	root_markers = {
		'.clangd',
		'.clang-tidy',
		'.clang-format',
		'compile_commands.json',
		'compile_flags.txt',
		'.git',
	},

	-- Offer utf-8 first because clangd otherwise warns about mixed offset encodings
	capabilities = {
		offsetEncoding = { 'utf-8', 'utf-16' },
	},

	on_attach = function(client, buffer)
		-- Jump between the source and header because clangd exposes it as an extension
		vim.keymap.set('n', '<leader>ch', function()
			local params = vim.lsp.util.make_text_document_params(buffer)
			client:request(
				'textDocument/switchSourceHeader',
				params,
				function(err, result)
					if err then
						vim.notify(err.message, vim.log.levels.ERROR)
					elseif not result then
						vim.notify('No source or header found', vim.log.levels.WARN)
					else
						vim.cmd.edit(vim.uri_to_fname(result))
					end
				end,
				buffer
			)
		end, { buffer = buffer, desc = 'Switch source and header' })
	end,
}
