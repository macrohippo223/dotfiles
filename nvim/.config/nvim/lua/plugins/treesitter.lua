return {
	{
		"nvim-treesitter/nvim-treesitter",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			require("nvim-treesitter").install({
				"lua",
				"javascript",
				"typescript",
				"tsx",
				"rust",
				"html",
				"css",
				"go",
				"python",
				"json",
				"bash",
				"toml",
				"fish",
			})

			vim.treesitter.start()
			vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end,
	},
}
