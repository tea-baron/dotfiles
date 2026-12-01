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
	vim.diagnostic.open_float({ border = "single", focusable = true })
end

local function find_prev_buffer_jump(jumplist, current_pos, current_buf)
	for pos = current_pos - 1, 1, -1 do
		local bufnr = jumplist[pos].bufnr
		if bufnr ~= current_buf and vim.api.nvim_buf_is_valid(bufnr) then
			return pos
		end
	end
	return nil
end

local function find_next_buffer_jump(jumplist, current_pos, current_buf)
	local next_buf = nil
	local target_pos = nil
	for pos = current_pos + 1, #jumplist do
		local bufnr = jumplist[pos].bufnr
		if not next_buf and bufnr ~= current_buf and vim.api.nvim_buf_is_valid(bufnr) then
			next_buf = bufnr
			target_pos = pos
		elseif next_buf and bufnr == next_buf then
			target_pos = pos
		elseif next_buf then
			break
		end
	end
	return target_pos
end

local function jump_jumplist_buffer(direction)
	local jumplist, idx = unpack(vim.fn.getjumplist())
	if #jumplist == 0 then
		return
	end
	local current_buf = vim.api.nvim_get_current_buf()
	local current_pos = idx + 1
	local target_pos = direction < 0
			and find_prev_buffer_jump(jumplist, current_pos, current_buf)
		or find_next_buffer_jump(jumplist, current_pos, current_buf)

	if not target_pos then
		return
	end
	local steps = math.abs(target_pos - current_pos)
	local key = direction < 0 and "\15" or "\9" -- <C-o> or <C-i>
	vim.cmd("normal! " .. tostring(steps) .. key)
end

local function jump_next_buffer_in_jumplist()
	jump_jumplist_buffer(1)
end

local function jump_previous_buffer_in_jumplist()
	jump_jumplist_buffer(-1)
end

register_keymaps({
	-- General navigation & editing
	{ "<Esc>", "<cmd>nohlsearch<CR>", desc = "Clear search highlights" },
	{ "<Esc><Esc>", "<C-\\><C-n>", mode = "t", desc = "Exit terminal mode" },
	{ "U", "<C-R>", desc = "Redo last change" },
	{ "$", "$h", mode = { "n", "v" } },
	{ "d", '"_d', mode = { "n", "v" }, desc = "Delete without yanking" },
	{ "p", "P", mode = "x", desc = "Paste without yanking selection" },
	{ "<Tab>", jump_next_buffer_in_jumplist, desc = "Next buffer in jumplist" },
	{ "<S-Tab>", jump_previous_buffer_in_jumplist, desc = "Previous buffer in jumplist" },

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
