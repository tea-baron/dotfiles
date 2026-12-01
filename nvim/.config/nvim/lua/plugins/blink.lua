local function resolve_path_icon(ctx)
	if ctx.source_name ~= "Path" then
		return nil, nil
	end
	local category = vim.endswith(ctx.label, "/") and "directory" or "file"
	local icon, hl = require("mini.icons").get(category, ctx.label)
	return icon, hl
end

require("blink.cmp").setup({
	keymap = {
		preset = "default",
		["<C-p>"] = { "select_prev", "fallback" },
		["<C-n>"] = { "select_next", "fallback" },
		["<CR>"] = { "accept", "fallback" },
	},
	signature = {
		enabled = true,
		window = {
			border = "double",
			show_documentation = true,
		},
	},
	appearance = {
		nerd_font_variant = "mono",
	},
	completion = {
		menu = {
			border = "double",
			draw = {
				components = {
					kind_icon = {
						text = function(ctx)
							local icon = resolve_path_icon(ctx) or ctx.kind_icon
							return icon .. ctx.icon_gap
						end,
						highlight = function(ctx)
							local icon, hl = resolve_path_icon(ctx)
							return icon and hl or ctx.kind_hl
						end,
					},
				},
			},
		},
		documentation = { auto_show = false },
	},
	sources = {
		default = { "lsp", "path", "snippets", "buffer" },
	},
})
