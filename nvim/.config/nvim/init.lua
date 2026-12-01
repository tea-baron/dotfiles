require("config.options")
require("config.keymaps")
require("config.autocommands")
require("config.lsp")

vim.cmd.colorscheme("dusk")

-- Vendored native Lua modules (zero external dependencies)
require("modules.bigfile").setup()
require("modules.virtcolumn").setup({ char = "┊", column = 88 })
require("modules.statusline").setup()
require("modules.colorizer").setup()

-- Native vim.pack plugins & setup
require("config.pack")
