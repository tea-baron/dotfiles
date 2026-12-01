-- Seamless navigation and resizing between Neovim splits, terminals, and WezTerm panes.
-- Pinned to v2.1.1-final in `config/pack.lua` for WezTerm + move_cursor_previous.
local register_keymaps = require("config.keymap_registry").register_keymaps
local smart_splits = require("smart-splits")

smart_splits.setup({ at_edge = "stop" })

local function term_move(method)
	return string.format("<C-\\><C-n><cmd>lua require('smart-splits').%s()<CR>", method)
end

register_keymaps({
	-- Move between splits, terminals, and WezTerm panes (Normal mode)
	{ "<C-h>", smart_splits.move_cursor_left, desc = "Move to left split/pane" },
	{ "<C-j>", smart_splits.move_cursor_down, desc = "Move to lower split/pane" },
	{ "<C-k>", smart_splits.move_cursor_up, desc = "Move to upper split/pane" },
	{ "<C-l>", smart_splits.move_cursor_right, desc = "Move to right split/pane" },
	{ "<C-\\>", smart_splits.move_cursor_previous, desc = "Move to previous split/pane" },

	-- Move out of Terminal mode synchronously (`<C-\><C-n>` runs before `wincmd`)
	{ "<C-h>", term_move("move_cursor_left"), mode = "t", desc = "Move to left split/pane" },
	{ "<C-j>", term_move("move_cursor_down"), mode = "t", desc = "Move to lower split/pane" },
	{ "<C-k>", term_move("move_cursor_up"), mode = "t", desc = "Move to upper split/pane" },
	{ "<C-l>", term_move("move_cursor_right"), mode = "t", desc = "Move to right split/pane" },
	{ "<C-\\>", term_move("move_cursor_previous"), mode = "t", desc = "Move to previous split/pane" },

	-- Resize splits/panes (`Option+Shift+hjkl` avoids `mini.move`'s `Option+hjkl`)
	{ "<M-S-h>", smart_splits.resize_left, mode = { "n", "t" }, desc = "Resize split left" },
	{ "<M-S-j>", smart_splits.resize_down, mode = { "n", "t" }, desc = "Resize split down" },
	{ "<M-S-k>", smart_splits.resize_up, mode = { "n", "t" }, desc = "Resize split up" },
	{ "<M-S-l>", smart_splits.resize_right, mode = { "n", "t" }, desc = "Resize split right" },
})
