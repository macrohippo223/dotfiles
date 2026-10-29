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
					"pyright",
					"ruff",
					"rust_analyzer",
					"gopls",
					"golangci_lint_ls",
					"oxlint",
					"taplo",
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
					-- Disable Ruff's hover provider in favor of Pyright's superior documentation hover
					client.server_capabilities.hoverProvider = false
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

					-- 6. Disable advanced project-wide linting natively, golangci-lint already includes staticcheck
					staticcheck = false,
				},
			})

			vim.lsp.config("golangci_lint_ls", {
				capabilities = capabilities,
				filetypes = { "go", "gomod" },
				init_options = {
					-- Passes the correct execution command to the language server
					command = { "golangci-lint", "run", "--out-format", "json", "--issues-exit-code=1" },
				},
			})

			-- *.go files Import organization; no need of goimports
			vim.api.nvim_create_autocmd("BufWritePre", {
				pattern = "*.go",
				callback = function()
					local clients = vim.lsp.get_clients({
						bufnr = 0,
						name = "gopls",
					})

					if #clients == 0 then
						return
					end

					-- Synchronously request gopls to organize imports
					local params = vim.lsp.util.make_range_params(nil, clients[1].offset_encoding)
					params.context = { only = { "source.organizeImports" } }

					local result = vim.lsp.buf_request_sync(0, "textDocument/codeAction", params, 1000)

					for _, res in pairs(result or {}) do
						for _, r in pairs(res.result or {}) do
							if r.edit then
								vim.lsp.util.apply_workspace_edit(r.edit, "utf-8")
							end
						end
					end

					-- Synchronously request gopls to format the code
					vim.lsp.buf.format({ async = false })
				end,
			})

			vim.lsp.config("oxlint", {
				capabilities = capabilities,
				cmd = { "oxlint", "--lsp" },
				filetypes = { "javascript", "typescript", "tsx" },
				root_markers = { "package.json", ".git", ".oxlintrc.json" },
			})

			vim.lsp.config("taplo", {
				capabilities = capabilities,
			})

			vim.lsp.enable({
				"lua_ls",
				"pyright",
				"ruff",
				"rust_analyzer",
				"gopls",
				"golangci_lint_ls",
				"oxlint",
				"taplo",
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
