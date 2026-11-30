local register_keymaps = require("config.keymap_registry").register_keymaps

local function show_hover_documentation()
	vim.lsp.buf.hover()
end

local function trigger_code_action()
	vim.lsp.buf.code_action()
end

local function rename_symbol()
	vim.lsp.buf.rename()
end

local function format_buffer()
	require("conform").format({ lsp_format = "fallback" })
end

local function show_all_virtual_diagnostics()
	vim.diagnostic.config({ virtual_lines = true })
end

local function show_current_line_diagnostics()
	vim.diagnostic.config({ virtual_lines = { current_line = true } })
end

local function hide_virtual_diagnostics()
	vim.diagnostic.config({ virtual_lines = false })
end

local function open_diagnostic_float()
	vim.diagnostic.open_float({ border = "double", focusable = true })
end

register_keymaps({
	-- General navigation & editing
	{ "<Esc>", "<cmd>nohlsearch<CR>", desc = "Clear search highlights" },
	{ "U", "<C-R>", desc = "Redo last change" },
	{ "$", "$h", mode = { "n", "v" } },
	{ "d", '"_d', mode = { "n", "v" }, desc = "Delete without yanking" },
	{ "<Tab>", "<cmd>bnext<CR>", desc = "Next buffer" },
	{ "<S-Tab>", "<cmd>bprevious<CR>", desc = "Previous buffer" },

	-- Shifted home row: H (hover), J/K (smooth scroll), L (Flash leap)
	{ "H", show_hover_documentation, desc = "Hover documentation" },
	{ "J", "<C-d>", mode = { "n", "x" }, remap = true, desc = "Scroll down half-page" },
	{ "K", "<C-u>", mode = { "n", "x" }, remap = true, desc = "Scroll up half-page" },

	-- Window splits (`<leader>s*`)
	{ "<leader>sv", "<C-w>v", desc = "Split vertically" },
	{ "<leader>sh", "<C-w>s", desc = "Split horizontally" },
	{ "<leader>se", "<C-w>=", desc = "Make splits equal size" },
	{ "<leader>sx", "<cmd>close<CR>", desc = "Close current split" },

	-- Diagnostics (`<leader>x*`)
	{ "<leader>xa", show_all_virtual_diagnostics, desc = "All diagnostics" },
	{ "<leader>xc", show_current_line_diagnostics, desc = "Only current line diagnostics" },
	{ "<leader>xx", hide_virtual_diagnostics, desc = "Disable diagnostics" },
	{ "<leader>xf", open_diagnostic_float, desc = "Show float diagnostics" },

	-- Code actions & commenting (`<leader>c*`)
	{ "<leader>ca", trigger_code_action, mode = { "n", "x" }, desc = "Code action" },
	{ "<leader>cc", "gcc", remap = true, desc = "Toggle line comment" },
	{ "<leader>cc", "gc", mode = "x", remap = true, desc = "Toggle selection comment" },
	{ "<leader>cf", format_buffer, mode = { "n", "x" }, desc = "Format buffer or selection" },
	{ "<leader>ch", show_hover_documentation, desc = "Hover documentation" },
	{ "<leader>cn", rename_symbol, desc = "Rename symbol" },
})
