require("conform").setup({
	formatters_by_ft = {
		lua = { "stylua" },
		javascript = { "prettier" },
		javascriptreact = { "prettier" },
		typescript = { "prettier" },
		typescriptreact = { "prettier" },
		html = { "prettier" },
		css = { "prettier" },
		scss = { "prettier" },
		markdown = { "prettier" },
		toml = { "prettier" },
		json = { "prettier" },
	},
	formatters = {
		prettier = {
			prepend_args = {
				"--single-quote",
				"--jsx-single-quote=true",
			},
		},
	},
})
