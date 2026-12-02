-- Seamless navigation and resizing between Neovim splits, terminals, and WezTerm panes.
-- Pinned to v2.1.1-final in `config/pack.lua` for WezTerm + move_cursor_previous.
local register_keymaps = require("config.keymap_registry").register_keymaps
local smart_splits = require("smart-splits")

-- Inside isolated VMs (`sb --vm`) or SSH sessions running under WezTerm, `wezterm cli`
-- isn't reachable. Disable the CLI mux backend (avoiding ENOENT errors) and bridge
-- `IS_NVIM` + outer-edge navigation/resizing over pure PTY OSC 1337 user vars.
local use_osc_bridge = (vim.env.TERM_PROGRAM or ""):lower() == "wezterm" and vim.fn.executable("wezterm") == 0

if use_osc_bridge then
	smart_splits.setup({ at_edge = "stop", multiplexer_integration = false })

	local osc_seq = 0
	local function emit_wezterm_var(name, value)
		local seq = string.format("\x1b]1337;SetUserVar=%s=%s\x07", name, vim.base64.encode(value))
		vim.fn["smart_splits#write_wezterm_var"](seq)
	end

	emit_wezterm_var("IS_NVIM", "true")
	local bridge_group = vim.api.nvim_create_augroup("smart_splits_osc_bridge", { clear = true })
	vim.api.nvim_create_autocmd("VimResume", {
		group = bridge_group,
		callback = function()
			emit_wezterm_var("IS_NVIM", "true")
		end,
	})
	vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
		group = bridge_group,
		callback = function()
			emit_wezterm_var("IS_NVIM", "false")
		end,
	})

	local WEZTERM_DIR = {
		left = "Left",
		down = "Down",
		up = "Up",
		right = "Right",
	}

	_G.__smart_splits_move = function(dir)
		local before = vim.api.nvim_get_current_win()
		smart_splits["move_cursor_" .. dir]()
		if vim.api.nvim_get_current_win() == before then
			osc_seq = osc_seq + 1
			emit_wezterm_var("SMART_SPLITS_NAV", WEZTERM_DIR[dir] .. ":" .. osc_seq)
		end
	end

	_G.__smart_splits_resize = function(dir)
		local win = vim.api.nvim_get_current_win()
		local w0, h0 = vim.api.nvim_win_get_width(win), vim.api.nvim_win_get_height(win)
		smart_splits["resize_" .. dir]()
		if vim.api.nvim_win_get_width(win) == w0 and vim.api.nvim_win_get_height(win) == h0 then
			osc_seq = osc_seq + 1
			emit_wezterm_var("SMART_SPLITS_RESIZE", WEZTERM_DIR[dir] .. ":3:" .. osc_seq)
		end
	end
else
	smart_splits.setup({ at_edge = "stop" })
end

local function move_fn(dir)
	if use_osc_bridge then
		return function()
			_G.__smart_splits_move(dir)
		end
	end
	return smart_splits["move_cursor_" .. dir]
end

local function resize_fn(dir)
	if use_osc_bridge then
		return function()
			_G.__smart_splits_resize(dir)
		end
	end
	return smart_splits["resize_" .. dir]
end

local function term_move(dir)
	if use_osc_bridge then
		return string.format("<C-\\><C-n><cmd>lua __smart_splits_move('%s')<CR>", dir)
	end
	return string.format("<C-\\><C-n><cmd>lua require('smart-splits').move_cursor_%s()<CR>", dir)
end

register_keymaps({
	-- Move between splits, terminals, and WezTerm panes (Normal mode)
	{ "<C-h>", move_fn("left"), desc = "Move to left split/pane" },
	{ "<C-j>", move_fn("down"), desc = "Move to lower split/pane" },
	{ "<C-k>", move_fn("up"), desc = "Move to upper split/pane" },
	{ "<C-l>", move_fn("right"), desc = "Move to right split/pane" },
	{ "<C-\\>", smart_splits.move_cursor_previous, desc = "Move to previous split/pane" },

	-- Move out of Terminal mode synchronously (`<C-\><C-n>` runs before `wincmd`)
	{ "<C-h>", term_move("left"), mode = "t", desc = "Move to left split/pane" },
	{ "<C-j>", term_move("down"), mode = "t", desc = "Move to lower split/pane" },
	{ "<C-k>", term_move("up"), mode = "t", desc = "Move to upper split/pane" },
	{ "<C-l>", term_move("right"), mode = "t", desc = "Move to right split/pane" },
	{
		"<C-\\>",
		"<C-\\><C-n><cmd>lua require('smart-splits').move_cursor_previous()<CR>",
		mode = "t",
		desc = "Move to previous split/pane",
	},

	-- Resize splits/panes (`Option+Shift+hjkl` avoids `mini.move`'s `Option+hjkl`)
	{ "<M-S-h>", resize_fn("left"), mode = { "n", "t" }, desc = "Resize split left" },
	{ "<M-S-j>", resize_fn("down"), mode = { "n", "t" }, desc = "Resize split down" },
	{ "<M-S-k>", resize_fn("up"), mode = { "n", "t" }, desc = "Resize split up" },
	{ "<M-S-l>", resize_fn("right"), mode = { "n", "t" }, desc = "Resize split right" },
})
