-- Consolidated mini.nvim modules (icons, surround, align, move).

-- Icons (styled by dusk's MiniIcons* pastel groups; mocks nvim-web-devicons)
local mini_icons = require("mini.icons")
mini_icons.setup()
mini_icons.mock_nvim_web_devicons()

-- Surround (`s*` namespace, collision-free since Flash moved to `L`)
require("mini.surround").setup({
	highlight_duration = 500,
	n_lines = 20,
	respect_selection_type = false,
	search_method = "cover",
	mappings = {
		add = "sa",
		delete = "sd",
		find = "sf",
		find_left = "sF",
		highlight = "sh",
		replace = "sr",
		update_n_lines = "sn",
		suffix_last = "l",
		suffix_next = "n",
	},
})

-- Align (`ga` / `gA`)
require("mini.align").setup({
	mappings = {
		start = "ga",
		start_with_preview = "gA",
	},
})

-- Move lines/selections with Alt+hjkl
require("mini.move").setup({
	mappings = {
		left = "<M-h>",
		right = "<M-l>",
		down = "<M-j>",
		up = "<M-k>",
		line_left = "<M-h>",
		line_right = "<M-l>",
		line_down = "<M-j>",
		line_up = "<M-k>",
	},
	options = {
		reindent_linewise = true,
	},
})
