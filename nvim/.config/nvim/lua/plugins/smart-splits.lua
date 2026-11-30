-- Seamless navigation between Neovim splits and WezTerm panes.
-- Pinned to v2.1.1-final in `config/pack.lua` for WezTerm + move_cursor_previous.
local register_keymaps = require("config.keymap_registry").register_keymaps
local smart_splits = require("smart-splits")

smart_splits.setup({ at_edge = "stop" })

register_keymaps({
	{ "<C-h>", smart_splits.move_cursor_left, desc = "Move to left split/pane" },
	{ "<C-j>", smart_splits.move_cursor_down, desc = "Move to lower split/pane" },
	{ "<C-k>", smart_splits.move_cursor_up, desc = "Move to upper split/pane" },
	{ "<C-l>", smart_splits.move_cursor_right, desc = "Move to right split/pane" },
	{ "<C-\\>", smart_splits.move_cursor_previous, desc = "Move to previous split/pane" },
})
