-- Core Neovim editor options, folding, and diagnostic presentation.

-- =============================================================================
-- Leader & Built-in Plugins
-- =============================================================================

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- =============================================================================
-- Line Numbers, Indentation & Wrapping
-- =============================================================================

vim.opt.relativenumber = true
vim.opt.number = true
vim.opt.breakindent = true
vim.opt.wrap = false

local tab_width = 4
vim.opt.tabstop = tab_width
vim.opt.shiftwidth = tab_width
vim.opt.expandtab = true
vim.opt.autoindent = true
vim.opt.smartindent = false -- Treesitter handles language-aware indentation

-- =============================================================================
-- Search, Editing & Persistence
-- =============================================================================

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.inccommand = "split" -- Live preview split for native :s commands
vim.opt.jumpoptions = "stack" -- Browser-style back/forward stack for <C-o>/<C-i>

vim.opt.backspace = "indent,eol,start"
vim.opt.clipboard:append("unnamedplus")
vim.opt.confirm = true
vim.opt.undofile = true
vim.opt.undodir = vim.fn.stdpath("data") .. "/undo"
vim.opt.autoread = true
vim.opt.updatetime = 250

-- =============================================================================
-- Appearance, Scrolling & Splits
-- =============================================================================

vim.opt.termguicolors = true
vim.opt.background = "dark"
vim.opt.guicursor = "n-v-c-sm:block-Cursor,i-ci-ve:ver25-Cursor,r-cr-o:hor20-Cursor"
vim.opt.signcolumn = "yes"
vim.opt.showmode = false -- Mode is rendered by modules.statusline
vim.opt.scrolloff = 6
vim.opt.sidescrolloff = 8

vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.winborder = "single"
vim.opt.fillchars:append({ horiz = "─", vert = "│" })
vim.opt.diffopt:append({ "algorithm:histogram", "linematch:60", "vertical" })

-- =============================================================================
-- Folding & Semantic Highlighting
-- =============================================================================

vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.o.foldmethod = "expr"
vim.o.foldlevel = 99

-- Give LSP semantic tokens priority over Treesitter captures
vim.highlight.priorities.semantic_tokens = 101

-- =============================================================================
-- Diagnostics
-- =============================================================================

local diagnostic_symbols = { Error = "", Info = "", Hint = "󰌶", Warn = "" }
local sign_text = {}
for name, icon in pairs(diagnostic_symbols) do
	sign_text[vim.diagnostic.severity[name:upper()]] = icon
end

vim.diagnostic.config({
	virtual_lines = { current_line = true },
	signs = { text = sign_text },
})
