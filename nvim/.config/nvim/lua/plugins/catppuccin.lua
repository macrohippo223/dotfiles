return {
	"catppuccin/nvim",
	name = "catppuccin",
	priority = 1000,
	opts = {
		flavour = "mocha",
		background = {
			--light = "latte",
			dark = "mocha",
		},
		integrations = {
			cmp = true,
			gitsigns = true,
			nvimtree = true,
			telescope = true,
			treesitter = true,
		},
		lsp_styles = {
			virtual_text = {
				errors = { "bold" },
				hints = { "italic" },
				warnings = { "italic" },
				information = { "italic" },
				ok = { "italic" },
			},
			underlines = {
				errors = { "underline" },
				hints = { "underline" },
				warnings = { "underline" },
				information = { "underline" },
				ok = { "underline" },
			},
			inlay_hints = {
				background = true,
			},
		},
	},
	config = function(_, opts)
		require("catppuccin").setup(opts)
		-- vim.cmd.colorscheme("catppuccin")
	end,
}
