-- Color palettes for the custom "dusk" colorscheme.
-- Each variant defines the same semantic keys so adding a pastel light
-- palette later requires only filling in `M.light`.

local M = {}

M.dark = {
	-- Base surfaces (from darkest to lightest)
	bg_dim = "#16191d",
	bg0 = "#1c2025", -- Main editor background
	bg1 = "#21262c", -- Floats, popup menus, subtle cursorline
	bg2 = "#2c323a", -- Statusline sections, inline code, subtle highlight
	bg3 = "#363d47", -- Visual selection, active surfaces
	bg4 = "#424a56", -- Subtle guides, dividers

	-- Foregrounds
	fg = "#e3e2d9", -- Primary text & variables (warm off-white)
	fg_bright = "#ececd5", -- High-contrast text (untracked files, etc.)
	fg_muted = "#c6ccd7", -- Secondary text (directories, subtle UI)
	fg_ui = "#dcdeef", -- Statusline foreground
	grey = "#7f8490", -- Comments, delimiters
	grey_dim = "#595f6f", -- Line numbers, non-text, whitespace
	indent = "#a8a8a8", -- Active indent scope / chunk
	float_border = "#70708f", -- Float & popup borders / muted float text
	pmenu_sel_bg = "#c2c9ff", -- Selected completion item background
	pmenu_sel_fg = "#16191d", -- Selected completion item foreground

	-- Syntax accents (extracted from your custom Sonokai overrides)
	red = "#C96D74", -- Keywords, control flow, operators
	orange = "#f39660", -- Builtins, properties/fields, labels
	yellow = "#e5c07b", -- Types, classes, enums, JSX tags, modules
	gold = "#ffcc66", -- Directories, emphasis
	green = "#61a670", -- Diffs, git added, snippets, accents
	string = "#8ab895", -- Soft pastel sage green for strings
	string_doc = "#7da089", -- Slightly muted sage for docstrings
	cyan = "#78b5b2", -- Soft muted teal (icons, secondary accents)
	blue = "#7CAAD9", -- Info, Nim numbers/booleans, secondary accents
	purple = "#AF86D1", -- Functions, methods, decorators
	const = "#979ED2", -- Constants, numbers, booleans, enum members

	-- Diagnostics
	diag_error = "#e06c75",
	diag_warn = "#E5C07B",
	diag_hint = "#98c379",
	diag_info = "#74ade9",

	-- Diff & Git
	diff_surface = "#232830",
	diff_staged = "#1e252e",
	diff_resolved = "#1d2627",
	diff_add = "#254231",
	diff_add_token = "#254231",
	diff_delete = "#47242c",
	diff_delete_fg = "#b8a8ad",
	diff_delete_token_bg = "#47242c",
	diff_delete_token_fg = "#f2cfd5",
	diff_change = "#212e3d",
	diff_text = "#324c69",
	git_add = "#61a670",
	git_change = "#e5c07b",
	git_delete = "#e06c75",

	-- Search & Match
	search_bg = "#3e4b5b",
	inc_search_bg = "#e5c07b",
	inc_search_fg = "#1c2025",
}

-- Placeholder for future pastel light variant.
-- When ready, populate with light-mode hex values using the exact same keys
-- as `M.dark`, and `:set background=light` / `:colorscheme dusk-light` will
-- apply every syntax, LSP, UI, and plugin group automatically.
M.light = nil

return M
