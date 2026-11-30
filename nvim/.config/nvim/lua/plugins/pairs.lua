-- Auto-closing pairs and HTML/JSX/Svelte tags.
require("nvim-autopairs").setup({
	check_ts = true,
	fast_wrap = {},
})

require("nvim-ts-autotag").setup({})
