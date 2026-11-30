local palettes = require("theme.palettes")
local groups = require("theme.groups")

local M = {}

---@param variant? "dark"|"light"
---@return table
function M.palette(variant)
	local key = variant or vim.o.background
	return palettes[key] or palettes.dark
end

---@param p table
local function set_terminal_colors(p)
	local ansi = {
		p.bg2,
		p.red,
		p.green,
		p.yellow,
		p.blue,
		p.purple,
		p.const,
		p.fg,
		p.grey,
		p.diag_error,
		p.diag_hint,
		p.gold,
		p.diag_info,
		p.purple,
		p.orange,
		p.fg_bright,
	}
	for i, color in ipairs(ansi) do
		vim.g["terminal_color_" .. (i - 1)] = color
	end
end

---@param variant? "dark"|"light"
function M.load(variant)
	local chosen = variant or vim.o.background
	if not palettes[chosen] then
		chosen = "dark"
	end

	vim.cmd("highlight clear")
	if vim.fn.exists("syntax_on") == 1 then
		vim.cmd("syntax reset")
	end

	vim.o.termguicolors = true
	vim.o.background = chosen
	vim.g.colors_name = "dusk"

	local p = palettes[chosen]
	for name, spec in pairs(groups.build(p)) do
		vim.api.nvim_set_hl(0, name, spec)
	end
	set_terminal_colors(p)
end

return M
