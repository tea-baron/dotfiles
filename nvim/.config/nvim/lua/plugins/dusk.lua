-- Unified dark/light colorscheme synced with WezTerm / OS appearance via OSC 11 & Mode 2031.
local dusk = require("dusk")
dusk.setup({ dark_terminal = false })

local syncing = false

local function apply_for_background(bg)
	local target = bg == "light" and "dusk-dawn" or "dusk-distilled"
	if vim.g.colors_name == target then
		return
	end
	syncing = true
	pcall(vim.cmd.colorscheme, target)
	syncing = false
end

-- Automatically follow terminal dark/light updates (WezTerm OS appearance or <Leader>T toggle)
vim.api.nvim_create_autocmd("OptionSet", {
	group = vim.api.nvim_create_augroup("dusk_sync_background", { clear = true }),
	pattern = "background",
	callback = function()
		if syncing then
			return
		end
		local next_bg = vim.v.option_new
		vim.schedule(function()
			apply_for_background(next_bg)
		end)
	end,
})

apply_for_background(vim.o.background)
