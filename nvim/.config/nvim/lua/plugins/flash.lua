-- Fast jump navigation on `L` so bare `s*` belongs cleanly to mini.surround.
local register_keymaps = require("config.keymap_registry").register_keymaps
local flash = require("flash")

flash.setup({
	modes = {
		search = { enabled = false },
		char = { jump_labels = true },
	},
})

local function start_leap()
	flash.jump()
end

local function toggle_flash_search()
	flash.toggle()
end

register_keymaps({
	{ "L", start_leap, mode = { "n", "x", "o" }, desc = "Leap (Flash)" },
	{ "<C-s>", toggle_flash_search, mode = "c", desc = "Toggle Flash search" },
})
