vim.o.timeout = true
vim.o.timeoutlen = 500

local which_key = require("which-key")
which_key.setup({ preset = "helix" })
which_key.add({
	{ "<leader>c", group = "code" },
	{ "<leader>d", group = "database" },
	{ "<leader>f", group = "find" },
	{ "<leader>g", group = "git" },
	{ "<leader>m", group = "multicursor" },
	{ "<leader>q", group = "quickfix & undo" },
	{ "<leader>s", group = "splits" },
	{ "<leader>t", group = "terminal" },
	{ "<leader>x", group = "diagnostics" },
})
