return {
	"nvimtools/none-ls.nvim",
	config = function()
		local null_ls = require("null-ls")
		local methods = null_ls.methods

		-- Custom Oxfmt formatter
		local oxfmt = {
			name = "oxfmt",
			method = methods.FORMATTING,
			filetypes = {
				"html",
				"css",
				"javascript",
				"javascriptreact",
				"typescript",
				"typescriptreact",
				"json",
				"vue",
				"yaml",
			},
			generator = null_ls.formatter({
				command = "oxfmt",
				args = { "--stdin-filepath", "$FILENAME" },
				to_stdin = true,
			}),
		}

		null_ls.setup({
			sources = {
				-- Lua
				null_ls.builtins.formatting.stylua,

				-- JavaScript / TypeScript / HTML / CSS / YAML
				oxfmt,

				-- disable Python (Ruff) formatters here since conform runs it too
				-- null_ls.builtins.formatting.ruff_format,

				-- Go
				null_ls.builtins.formatting.gofmt,

				-- disable Rust formatters here since conform runs it too
				-- null_ls.builtins.formatting.rustfmt,
			},
		})

		vim.keymap.set("n", "<leader>gf", function()
			vim.lsp.buf.format({
				filter = function(client)
					return client.name == "null-ls"
				end,
			})
		end, { desc = "Format buffer" })
	end,
}
