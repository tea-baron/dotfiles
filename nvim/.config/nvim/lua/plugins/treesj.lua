-- Treesitter-aware splitting and joining of code blocks.
local register_keymaps = require("config.keymap_registry").register_keymaps
local treesj = require("treesj")

treesj.setup({
	use_default_keymaps = false,
	max_join_length = 1000,
})

register_keymaps({
	{ "gj", treesj.join, desc = "Join block" },
	{ "gs", treesj.split, desc = "Split block" },
})
