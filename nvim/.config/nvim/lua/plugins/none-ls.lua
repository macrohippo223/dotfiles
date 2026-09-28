return {
	"nvimtools/none-ls.nvim",
	config = function()
		local null_ls = require("null-ls")

		null_ls.setup({
			sources = {
				null_ls.builtins.formatting.stylua,
				null_ls.builtins.completion.spell,
				-- python formatting
				-- null_ls.builtins.formatting.black,
				-- null_ls.builtins.formatting.isort,
				-- HTML, CSS, JS, TS
				--null_ls.builtins.diagnostics.eslint_d,
				--null_ls.builtins.formatting.eslint_d,
				null_ls.builtins.formatting.prettier.with({
					filetypes = {
						"html",
						"css",
						"json",
						"javascript",
						"javascriptreact",
						"typescript",
						"typescriptreact",
					},
				}),
				-- Go
				null_ls.builtins.formatting.gofmt,
				null_ls.builtins.formatting.goimports,
				-- rust - rust_analyzer automatically manages, done under lsp-config.lua
			},
		})
		vim.keymap.set("n", "<leader>gf", vim.lsp.buf.format, {})
	end,
}
