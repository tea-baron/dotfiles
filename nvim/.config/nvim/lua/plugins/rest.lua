-- HTTP client for `.http` files via kulala.nvim (zero LuaRocks/extra plugin deps).
-- Initialized lazily on first `.http` / `.rest` buffer.
local register_keymaps = require("config.keymap_registry").register_keymaps

local is_initialized = false

local function attach_http_keymaps(event)
	local kulala = require("kulala")
	if not is_initialized then
		kulala.setup({})
		is_initialized = true
	end

	register_keymaps({
		-- `<S-CR>` uses the WezTerm Shift+Enter CSI-u binding.
		{ "<CR>", kulala.run, desc = "Run request under cursor" },
		{ "<S-CR>", kulala.replay, desc = "Replay last request" },
		{ "<leader>hr", kulala.run, desc = "Run request under cursor" },
		{ "<leader>ho", kulala.inspect, desc = "Inspect current request" },
		{ "<leader>he", kulala.set_selected_env, desc = "Select env" },
		{ "<leader>hc", kulala.copy, desc = "Copy request as curl" },
	}, { buffer = event.buf })
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("custom_http_client", { clear = true }),
	pattern = { "http", "rest" },
	callback = attach_http_keymaps,
})
