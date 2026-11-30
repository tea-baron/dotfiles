local treesitter = require("nvim-treesitter")

treesitter.setup({ install_dir = vim.fn.stdpath("data") .. "/site" })
treesitter.install({
	"python",
	"json",
	"yaml",
	"toml",
	"javascript",
	"typescript",
	"tsx",
	"html",
	"css",
	"markdown",
	"markdown_inline",
	"svelte",
	"bash",
	"lua",
	"dockerfile",
	"sql",
	"vim",
	"gitignore",
	"http",
	"regex",
	"nim",
	"kotlin",
	"swift",
	"c",
})
