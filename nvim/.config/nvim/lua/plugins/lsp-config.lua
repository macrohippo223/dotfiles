return {
	{
		"mason-org/mason.nvim",
		opts = {},
		config = function()
			require("mason").setup()
		end,
	},
	{
		"mason-org/mason-lspconfig.nvim",
		opts = {},
		dependencies = {
			{ "mason-org/mason.nvim", opts = {} },
			"neovim/nvim-lspconfig",
		},
		config = function()
			require("mason-lspconfig").setup({
				ensure_installed = {
					"lua_ls",
					"rust_analyzer",
					"ts_ls",
					"pyright",
					"ruff",
					"gopls",
					"html",
					"cssls",
					"jsonls",
				},
			})
		end,
	},
	{
		"neovim/nvim-lspconfig",
		config = function()
			local capabilities = require("cmp_nvim_lsp").default_capabilities()
			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						diagnostics = {
							globals = { "vim" },
						},
					},
				},
				capabilities = capabilities,
			})

			vim.lsp.config("pyright", {
				capabilities = capabilities,
				settings = {
					pyright = {
						-- Using Ruff's organize imports
						disableOrganizeImports = true,
					},
					python = {
						analysis = {
							-- Ignore all files for analysis to exclusively run Ruff for Linting
							-- this prevents duplicate lint warnings, keeping Pyright strictly for type checking.
							ignore = { "*" },
						},
					},
				},
			})

			vim.lsp.config("ruff", {
				capabilities = capabilities,
				on_attach = function(client)
					if client.name == "ruff" then
						client.server_capabilities.hoverProvider = false
					end
				end,
			})

			vim.lsp.config("rust_analyzer", {
				capabilities = capabilities,
			}, {
				settings = {
					-- 1. Use Clippy for real-time linting suggestions instead of standard 'cargo check'
					checkOnSave = {
						command = "clippy",
					},

					-- 2. Clean up complete imports aggressively
					imports = {
						granularity = {
							group = "module",
						},
						prefix = "self",
					},

					-- 3. Supercharge inline type suggestions (Inlay Hints)
					inlayHints = {
						bindingModeHints = { enabled = true },
						closureReturnTypeHints = { enable = "always" },
						lifetimeElisionHints = { enable = "always", useParameterNames = true },
						parameterHints = { enabled = true },
						typeHints = { enable = true },
					},

					-- 4. Speed up compilation suggestions inside workspace trees
					cargo = {
						buildScripts = {
							enable = true,
						},
					},
					procMacro = {
						enable = true,
					},
				},
			})

			vim.lsp.config("gopls", {
				capabilities = capabilities,
			}, {
				settings = {
					-- 1. Show suggestions from packages you haven't explicitly imported yet
					completeUnimported = true,

					-- 2. Automatically insert placeholder arguments when completing a function
					usePlaceholders = true,

					-- 3. Run strict code formatting (requires gofumpt binary installed)
					gofumpt = true,

					-- 4. Enable powerful static analysis and look for unused parameters
					analyses = {
						unusedparams = true,
						shadow = true,
					},

					-- 5. Enable advanced visual code actions directly in the file
					codelenses = {
						generate = true,
						gc_details = true, -- Shows optimization/escape analysis notes
						run_govulncheck = true, -- Flags known security vulnerabilities
						tidy = true,
					},
				},
			})

			vim.lsp.config("ts_ls", { capabilities = capabilities }, {
				settings = {
					typescript = {
						suggest = {
							autoImports = false, -- Stops LSP from suggesting every npm package word
						},
					},
				},
			})

			vim.lsp.config("html", { capabilities = capabilities })
			vim.lsp.config("cssls", { capabilities = capabilities })
			vim.lsp.config("jsonls", { capabilities = capabilities })

			vim.lsp.enable({
				"lua_ls",
				"pyright",
				"rust_analyzer",
				"gopls",
				"ts_ls",
				"html",
				"cssls",
				"jsonls",
			})

			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(args)
					local opts = { buffer = args.buf, silent = true }

					-- Navigation
					vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
					vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
					vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
					vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
					vim.keymap.set("n", "gt", vim.lsp.buf.type_definition, opts)

					-- Information
					vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
					vim.keymap.set("n", "<C-k>", vim.lsp.buf.signature_help, opts)

					-- Actions
					vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
					vim.keymap.set("v", "<leader>ca", vim.lsp.buf.code_action, opts)

					-- Refactoring
					vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)

					-- Diagnostics
					vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)
					vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)
					vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, opts)
					vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, opts)

					-- Formatting
					vim.keymap.set("n", "<leader>f", vim.lsp.buf.format, opts)
				end,
			})
			vim.keymap.set("n", "<leader>li", function()
				vim.print(vim.tbl_map(function(client)
					return client.name
				end, vim.lsp.get_clients({ bufnr = 0 })))
			end, { desc = "LSP clients" })
		end,
	},
}
