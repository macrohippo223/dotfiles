return {
	{
		"hrsh7th/cmp-nvim-lsp",
		config = function()
			require("cmp").setup({
				sources = {
					{
						name = "nvim_lsp",
						-- Filter out generic 'Text' suggestions (Kind item 1)
						entry_filter = function(entry)
							return require("cmp.types").lsp.CompletionItemKind[entry:get_kind()] ~= "Text"
						end,
					},
					{ name = "nvim_lsp" },
					{ name = "luasnip" },
					{ name = "buffer" },
					{ name = "path" },
				},
			})
		end,
	},
	{
		"L3MON4D3/LuaSnip",
		dependencies = {
			"saadparwaiz1/cmp_luasnip",
			"rafamadriz/friendly-snippets",
		},
		config = function()
			local luasnip = require("luasnip")
			-- Tell LuaSnip to load VS Code style snippets from standard folders
			require("luasnip.loaders.from_vscode").lazy_load()

			-- If you want your own custom VS Code snippet folder, point to it like this:
			-- require("luasnip.loaders.from_vscode").lazy_load({ paths = { "./my-custom-snippets" } })

			-- Optional: Auto-load snippets when changing filetypes
			-- (Helps if linters modify the buffer state dynamically)
			luasnip.config.setup({
				history = true,
				updateevents = "TextChanged,TextChangedI",
				-- Don't expand snippets if the cursor is inside a comment or string literal
				enable_autosnippets = true,
				ft_func = function()
					return vim.split(vim.bo.filetype, ".", { plain = true })
				end,
			})
		end,
	},
	{
		"hrsh7th/nvim-cmp",
		dependencies = {
			"hrsh7th/cmp-nvim-lsp",
			"hrsh7th/cmp-buffer",
			"hrsh7th/cmp-path",
			"L3MON4D3/LuaSnip",
			"saadparwaiz1/cmp_luasnip",
			"rafamadriz/friendly-snippets",
		},
		config = function()
			local cmp = require("cmp")
			local luasnip = require("luasnip")
			local types = require("cmp.types")

			require("luasnip.loaders.from_vscode").lazy_load()

			local kind_priority = {
				[types.lsp.CompletionItemKind.Snippet] = 1,
				[types.lsp.CompletionItemKind.Variable] = 2,
				[types.lsp.CompletionItemKind.Method] = 3,
				[types.lsp.CompletionItemKind.Function] = 4,
				-- All other kinds will fallback to a lower priority
			}

			cmp.setup({
				performance = {
					max_view_entries = 15, -- Only shows the top 15 matches at a time
				},

				completion = {
					keyword_length = 1,
				},

				snippet = {
					expand = function(args)
						require("luasnip").lsp_expand(args.body)
					end,
				},

				window = {
					completion = cmp.config.window.bordered({
						border = "rounded",
						winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,CursorLine:PmenuSel,Search:None",
					}),
					documentation = cmp.config.window.bordered({
						border = "rounded",
						winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,Search:None",
					}),
				},

				mapping = cmp.mapping.preset.insert({
					["<C-b>"] = cmp.mapping.scroll_docs(-4),
					["<C-f>"] = cmp.mapping.scroll_docs(4),
					["<C-Space>"] = cmp.mapping.complete(),
					["<C-e>"] = cmp.mapping.abort(),
					["<CR>"] = cmp.mapping.confirm({ select = true }),

					-- Replicate VS Code's Tab jump behaviors
					["<Tab>"] = cmp.mapping(function(fallback)
						if cmp.visible() then
							cmp.select_next_item()
						elseif luasnip.expand_or_jumpable() then
							luasnip.expand_or_jump()
						else
							fallback()
						end
					end, { "i", "s" }),

					["<S-Tab>"] = cmp.mapping(function(fallback)
						if cmp.visible() then
							cmp.select_prev_item()
						elseif luasnip.jumpable(-1) then
							luasnip.jump(-1)
						else
							fallback()
						end
					end, { "i", "s" }),
				}),

				sources = cmp.config.sources({
					{
						name = "nvim_lsp",
						priority = 1000,
						entry_filter = function(entry)
							local kind = entry:get_kind()
							return kind ~= require("cmp.types").lsp.CompletionItemKind.Text
						end,
					},
					{
						name = "luasnip",
						priority = 750,
					},
					{
						name = "path",
						priority = 500,
					},
				}, {
					{
						name = "buffer",
						priority = 250,
						keyword_length = 2,
						option = {
							get_bufnrs = function()
								return { vim.api.nvim_get_current_buf() }
							end,
						},
					},
				}),

				sorting = {
					priority_weight = 2,
					comparators = {
						-- 1. First, sort by your custom kind priority
						function(entry1, entry2)
							local kind1 = entry1:get_kind()
							local kind2 = entry2:get_kind()

							local p1 = kind_priority[kind1] or 100
							local p2 = kind_priority[kind2] or 100

							if p1 ~= p2 then
								return p1 < p2
							end
						end,

						-- 2. Fallback to default nvim-cmp comparators if priorities are equal
						cmp.config.compare.offset,
						cmp.config.compare.exact,
						cmp.config.compare.score,
						cmp.config.compare.recently_used,
						cmp.config.compare.locality,
						cmp.config.compare.kind,
						cmp.config.compare.sort_text,
						cmp.config.compare.length,
						cmp.config.compare.order,
					},
				},
			})
		end,
	},
}
