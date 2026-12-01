-- Core editor autocommands, each scoped to a reload-safe augroup.

local augroup = vim.api.nvim_create_augroup

-- Restore last cursor position when reopening files (excluding commit/rebase buffers)
local skip_restore_filetypes = {
	gitcommit = true,
	gitrebase = true,
	replacementinput = true,
	replacementpanel = true,
	replacementfooter = true,
}

vim.api.nvim_create_autocmd("BufReadPost", {
	group = augroup("restore_cursor_position", { clear = true }),
	callback = function(event)
		if skip_restore_filetypes[vim.bo[event.buf].filetype] then
			return
		end
		local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
		local line_count = vim.api.nvim_buf_line_count(event.buf)
		if mark[1] > 0 and mark[1] <= line_count then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

-- Brief visual highlight when yanking text
vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup("highlight_yank", { clear = true }),
	callback = function()
		vim.hl.on_yank({ timeout = 150 })
	end,
})

-- Reload buffers automatically when files change outside Neovim
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
	group = augroup("auto_checktime", { clear = true }),
	callback = function()
		if vim.o.buftype ~= "nofile" then
			vim.cmd("checktime")
		end
	end,
})

-- Enable spell checking for prose filetypes
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
	group = augroup("prose_spellcheck", { clear = true }),
	pattern = { "*.txt", "*.md", "*.tex" },
	callback = function()
		vim.opt_local.spell = true
		vim.opt_local.spelllang = "en"
	end,
})

-- Close auxiliary utility buffers with `q`
vim.api.nvim_create_autocmd("FileType", {
	group = augroup("close_with_q", { clear = true }),
	pattern = {
		"help",
		"lspinfo",
		"man",
		"qf",
		"startuptime",
		"checkhealth",
		"nvim-pack",
	},
	callback = function(event)
		vim.bo[event.buf].buflisted = false
		vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf, silent = true })
	end,
})

-- Rebalance splits when the terminal window is resized
vim.api.nvim_create_autocmd("VimResized", {
	group = augroup("resize_splits", { clear = true }),
	callback = function()
		vim.cmd("wincmd =")
	end,
})

-- Activate Treesitter highlighting on all supported filetypes
vim.api.nvim_create_autocmd("FileType", {
	group = augroup("treesitter_start", { clear = true }),
	pattern = "*",
	callback = function()
		pcall(vim.treesitter.start)
	end,
})

-- Use Treesitter-based indentation for Python
vim.api.nvim_create_autocmd("FileType", {
	group = augroup("python_treesitter_indent", { clear = true }),
	pattern = "python",
	callback = function()
		vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end,
})

-- Wrap markdown files and conceal code fences inside floating markdown docs (LSP hover)
vim.api.nvim_create_autocmd("FileType", {
	group = augroup("markdown_presentation", { clear = true }),
	pattern = "markdown",
	callback = function(event)
		vim.opt_local.wrap = true
		local window = vim.fn.bufwinid(event.buf)
		if window ~= -1 and vim.api.nvim_win_get_config(window).relative ~= "" then
			vim.wo[window].concealcursor = "nc"
		end
	end,
})

-- Guard normal file windows against losing gutter/number options after snacks preview or explorer
vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter" }, {
	group = augroup("restore_file_window_options", { clear = true }),
	callback = function(event)
		local win = vim.api.nvim_get_current_win()
		local buf = event.buf or vim.api.nvim_win_get_buf(win)
		if not vim.api.nvim_buf_is_valid(buf) or vim.api.nvim_win_get_buf(win) ~= buf then
			return
		end
		if vim.bo[buf].buftype ~= "" or vim.b[buf].bigfile then
			return
		end
		if vim.api.nvim_win_get_config(win).relative ~= "" then
			return
		end
		if vim.w[win].snacks_win or vim.w[win].snacks_layout or vim.w[win].snacks_picker_preview then
			return
		end
		vim.api.nvim_set_option_value("number", true, { win = win, scope = "local" })
		vim.api.nvim_set_option_value("relativenumber", true, { win = win, scope = "local" })
		vim.api.nvim_set_option_value("signcolumn", "yes", { win = win, scope = "local" })
		if vim.wo[win].statuscolumn == "" and vim.go.statuscolumn ~= "" then
			vim.api.nvim_set_option_value("statuscolumn", nil, { win = win, scope = "local" })
		end
	end,
})
