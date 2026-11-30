-- Git merge conflict resolution (temporary until custom difftastic module).
local register_keymaps = require("config.keymap_registry").register_keymaps

require("git-conflict").setup({
	default_mappings = false,
	highlights = {
		incoming = "DiffAdd",
		current = "DiffText",
	},
})

register_keymaps({
	{ "<leader>go", "<Plug>(git-conflict-ours)", desc = "Choose ours (current)" },
	{ "<leader>gt", "<Plug>(git-conflict-theirs)", desc = "Choose theirs (incoming)" },
	{ "<leader>gb", "<Plug>(git-conflict-both)", desc = "Choose both changes" },
	{ "<leader>g0", "<Plug>(git-conflict-none)", desc = "Choose none of the changes" },
	{ "g]", "<Plug>(git-conflict-next-conflict)", desc = "Next git conflict" },
	{ "g[", "<Plug>(git-conflict-previous-conflict)", desc = "Previous git conflict" },
})
