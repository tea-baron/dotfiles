-- Lightweight inline hex color highlighter replacing nvim-colorizer.lua.
-- Highlights #RGB and #RRGGBB hex literals only (no false positives on color words).

local M = {}

local ns = vim.api.nvim_create_namespace("custom_colorizer")
local hl_cache = {}

local function contrast_fg(hex)
	local r = tonumber(hex:sub(1, 2), 16)
	local g = tonumber(hex:sub(3, 4), 16)
	local b = tonumber(hex:sub(5, 6), 16)
	local luminance = (0.299 * r + 0.587 * g + 0.114 * b) / 255
	return luminance > 0.55 and "#16191d" or "#f0f0f0"
end

local function hl_for_hex(raw)
	local hex = raw:lower()
	if #hex == 3 then
		hex = hex:gsub(".", "%1%1")
	end
	local name = "CustomColorizer_" .. hex
	if not hl_cache[name] then
		vim.api.nvim_set_hl(0, name, { bg = "#" .. hex, fg = contrast_fg(hex) })
		hl_cache[name] = true
	end
	return name
end

local function highlight_buf(buf)
	if not vim.api.nvim_buf_is_valid(buf) then
		return
	end
	vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
	local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
	for row, line in ipairs(lines) do
		local pos = 1
		while true do
			local s, e, hex = line:find("#(%x+)", pos)
			if not s then
				break
			end
			if #hex == 6 or #hex == 3 then
				vim.api.nvim_buf_set_extmark(buf, ns, row - 1, s - 1, {
					end_col = e,
					hl_group = hl_for_hex(hex),
					priority = 200,
				})
			end
			pos = e + 1
		end
	end
end

---@param opts? { filetypes?: string[] }
function M.setup(opts)
	local fts = (opts and opts.filetypes)
		or { "css", "lua", "javascript", "typescript", "typescriptreact", "javascriptreact" }

	local group = vim.api.nvim_create_augroup("custom_colorizer", { clear = true })

	vim.api.nvim_create_autocmd("ColorScheme", {
		group = group,
		callback = function()
			hl_cache = {}
		end,
	})

	vim.api.nvim_create_autocmd("FileType", {
		group = group,
		pattern = fts,
		callback = function(ev)
			highlight_buf(ev.buf)
			vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI", "BufEnter" }, {
				group = group,
				buffer = ev.buf,
				callback = function(e)
					highlight_buf(e.buf)
				end,
			})
		end,
	})
end

return M
