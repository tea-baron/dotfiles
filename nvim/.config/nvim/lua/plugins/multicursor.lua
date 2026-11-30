-- Multi-cursor editing under `<leader>m*`.
local register_keymaps = require("config.keymap_registry").register_keymaps
local multicursor = require("multicursor-nvim")

multicursor.setup()

local function add_cursor_above()
	multicursor.lineAddCursor(-1)
end

local function add_cursor_below()
	multicursor.lineAddCursor(1)
end

local function skip_cursor_above()
	multicursor.lineSkipCursor(-1)
end

local function skip_cursor_below()
	multicursor.lineSkipCursor(1)
end

local function add_next_match()
	multicursor.matchAddCursor(1)
end

local function skip_next_match()
	multicursor.matchSkipCursor(1)
end

local function add_previous_match()
	multicursor.matchAddCursor(-1)
end

local function skip_previous_match()
	multicursor.matchSkipCursor(-1)
end

local function clear_or_enable_cursors()
	if not multicursor.cursorsEnabled() then
		multicursor.enableCursors()
	else
		multicursor.clearCursors()
	end
end

register_keymaps({
	{ "<M-Up>", add_cursor_above, mode = { "n", "x" }, desc = "Add cursor up" },
	{ "<M-Down>", add_cursor_below, mode = { "n", "x" }, desc = "Add cursor down" },
	{ "<M-C-Up>", skip_cursor_above, mode = { "n", "x" }, desc = "Skip cursor up" },
	{ "<M-C-Down>", skip_cursor_below, mode = { "n", "x" }, desc = "Skip cursor down" },

	{ "<leader>mn", add_next_match, mode = { "n", "x" }, desc = "Add cursor at next match" },
	{ "<leader>ms", skip_next_match, mode = { "n", "x" }, desc = "Skip next match" },
	{ "<leader>mN", add_previous_match, mode = { "n", "x" }, desc = "Add cursor at prev match" },
	{ "<leader>mS", skip_previous_match, mode = { "n", "x" }, desc = "Skip prev match" },
	{ "<leader>ma", multicursor.matchAllAddCursors, mode = { "n", "x" }, desc = "Add cursors to all matches" },
	{ "<leader>m/", multicursor.searchAllAddCursors, desc = "Add cursors to all search results" },

	{ "<C-q>", multicursor.toggleCursor, mode = { "n", "x" }, desc = "Toggle cursor active/inactive" },
	{ "<C-LeftMouse>", multicursor.handleMouse },
	{ "<C-LeftDrag>", multicursor.handleMouseDrag },
	{ "<C-LeftRelease>", multicursor.handleMouseRelease },
})

multicursor.addKeymapLayer(function(set_layer_keymap)
	set_layer_keymap({ "n", "x" }, "<leader>mx", multicursor.deleteCursor, {
		desc = "Delete main cursor",
	})
	set_layer_keymap("n", "<Esc>", clear_or_enable_cursors)
end)
