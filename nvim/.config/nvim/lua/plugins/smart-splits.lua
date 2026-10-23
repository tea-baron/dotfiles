-- This plugin allows us to move the cursor through neovim panes and wezterm panes with
-- one set of keys
return {
	"mrjones2014/smart-splits.nvim",
	-- v3 moved WezTerm support to a separate, still unstable plugin and removed move_cursor_previous.
	tag = "v2.1.1-final",
	lazy = false,
	config = function()
		require("smart-splits").setup({ at_edge = "stop" })

		vim.keymap.set("n", "<C-h>", require("smart-splits").move_cursor_left)
		vim.keymap.set("n", "<C-j>", require("smart-splits").move_cursor_down)
		vim.keymap.set("n", "<C-k>", require("smart-splits").move_cursor_up)
		vim.keymap.set("n", "<C-l>", require("smart-splits").move_cursor_right)
		vim.keymap.set("n", "<C-\\>", require("smart-splits").move_cursor_previous)
	end,
}
