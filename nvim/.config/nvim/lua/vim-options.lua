vim.opt.tabstop = 2 -- Number of spaces that a <Tab> counts for
vim.opt.shiftwidth = 2 -- Number of spaces to use for each step of (auto)indent
vim.opt.softtabstop = 2 -- Number of spaces that a <Tab> counts for while performing editing operations
vim.opt.expandtab = true -- Convert tabs to spaces

vim.opt.number = true
vim.opt.mouse = "a"

vim.g.rust_recommended_style = 0 -- Disbale rust style override

vim.diagnostic.config({
	virtual_text = false,
	virtual_lines = {
		current_line = true,
	},
	signs = true, -- Show error/warning icons in the gutter (sign column)
	underline = true, -- Underline the problematic code
	update_in_insert = true, -- false: don't update diagnostics while typing (waits for Normal mode)
	severity_sort = true, -- Order diagnostics by severity (Errors first)
})

-- Copy to wsl clipboard
vim.opt.clipboard:append("unnamedplus")

vim.g.clipboard = {
	name = "wsl-clip",
	copy = {
		["+"] = "clip.exe",
		["*"] = "clip.exe",
	},
	paste = {
		["+"] = "powershell.exe Get-Clipboard",
		["*"] = "powershell.exe Get-Clipboard",
	},
	cache_enabled = 0,
}
