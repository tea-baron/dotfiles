-- Declarative helper for registering keymaps cleanly across config and plugins.

local M = {}

---@class KeymapEntry
---@field [1] string Key sequence (lhs)
---@field [2] string|function Action (rhs)
---@field mode? string|string[] Vim modes (defaults to "n")
---@field desc? string Human-readable description for which-key
---@field remap? boolean Allow recursive mapping
---@field buffer? integer|boolean Buffer-local target

---@param entries KeymapEntry[]
---@param defaults? { buffer?: integer|boolean, mode?: string|string[] }
function M.register_keymaps(entries, defaults)
	defaults = defaults or {}
	for _, entry in ipairs(entries) do
		local modes = entry.mode or defaults.mode or "n"
		local options = {
			desc = entry.desc,
			remap = entry.remap,
			buffer = entry.buffer ~= nil and entry.buffer or defaults.buffer,
		}
		vim.keymap.set(modes, entry[1], entry[2], options)
	end
end

return M
