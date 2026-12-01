-- Native replacement for virt-column.nvim.
-- Draws a subtle vertical guide character at a target column on visible lines
-- without overwriting text or attaching to floats / special buffers.

local M = {}

local ns = vim.api.nvim_create_namespace("custom_virtcolumn")

---@param opts? { char?: string, column?: integer, hl?: string }
function M.setup(opts)
	opts = opts or {}
	local char = opts.char or "┊"
	local column = opts.column or 88
	local hl = opts.hl or "VirtColumn"
	local leftcol = 0

	vim.api.nvim_set_decoration_provider(ns, {
		on_win = function(_, win, buf)
			if vim.bo[buf].buftype ~= "" or vim.bo[buf].filetype == "bigfile" then
				return false
			end
			if vim.api.nvim_win_get_config(win).relative ~= "" then
				return false
			end
			leftcol = vim.api.nvim_win_call(win, function()
				return vim.fn.winsaveview().leftcol
			end)
			return true
		end,
		on_line = function(_, _, buf, row)
			local target = column - 1 - leftcol
			if target < 0 then
				return
			end
			local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ""
			if vim.fn.strdisplaywidth(line) >= column then
				return
			end
			vim.api.nvim_buf_set_extmark(buf, ns, row, 0, {
				virt_text = { { char, hl } },
				virt_text_win_col = target,
				virt_text_pos = "overlay",
				hl_mode = "combine",
				ephemeral = true,
			})
		end,
	})
end

return M
