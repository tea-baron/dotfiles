-- Native global statusline replacing lualine.nvim 1-for-1.
-- Layout: [mode] [searchcount] %= [diff] [diagnostics] [line:col] [lsp] [icon ft]

local M = {}

local mode_definitions = {
	n = { "NORMAL", "StatusLineModeNormal" },
	no = { "O-PENDING", "StatusLineModeNormal" },
	nov = { "O-PENDING", "StatusLineModeNormal" },
	noV = { "O-PENDING", "StatusLineModeNormal" },
	["no\22"] = { "O-PENDING", "StatusLineModeNormal" },
	niI = { "NORMAL", "StatusLineModeNormal" },
	niR = { "NORMAL", "StatusLineModeNormal" },
	niV = { "NORMAL", "StatusLineModeNormal" },
	nt = { "NORMAL", "StatusLineModeNormal" },
	v = { "VISUAL", "StatusLineModeVisual" },
	vs = { "VISUAL", "StatusLineModeVisual" },
	V = { "V-LINE", "StatusLineModeVisual" },
	Vs = { "V-LINE", "StatusLineModeVisual" },
	["\22"] = { "V-BLOCK", "StatusLineModeVisual" },
	["\22s"] = { "V-BLOCK", "StatusLineModeVisual" },
	s = { "SELECT", "StatusLineModeVisual" },
	S = { "S-LINE", "StatusLineModeVisual" },
	["\19"] = { "S-BLOCK", "StatusLineModeVisual" },
	i = { "INSERT", "StatusLineModeInsert" },
	ic = { "INSERT", "StatusLineModeInsert" },
	ix = { "INSERT", "StatusLineModeInsert" },
	R = { "REPLACE", "StatusLineModeReplace" },
	Rc = { "REPLACE", "StatusLineModeReplace" },
	Rx = { "REPLACE", "StatusLineModeReplace" },
	Rv = { "V-REPLACE", "StatusLineModeReplace" },
	c = { "COMMAND", "StatusLineModeCommand" },
	cv = { "EX", "StatusLineModeCommand" },
	ce = { "EX", "StatusLineModeCommand" },
	r = { "PROMPT", "StatusLineModeCommand" },
	rm = { "MORE", "StatusLineModeCommand" },
	["r?"] = { "CONFIRM", "StatusLineModeCommand" },
	["!"] = { "SHELL", "StatusLineModeCommand" },
	t = { "TERMINAL", "StatusLineModeInsert" },
}

local spinner_frames = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" }
local active_lsp_progress = {}
local filetype_icon_highlight_cache = {}

local function wrap_highlight(group_name, text)
	return "%#" .. group_name .. "#" .. text
end

local function build_mode_segment()
	local current_mode = vim.api.nvim_get_mode().mode
	local entry = mode_definitions[current_mode] or { current_mode:upper(), "StatusLineModeOther" }
	return wrap_highlight(entry[2], " " .. entry[1] .. " ")
end

local function build_searchcount_segment()
	if vim.bo.filetype == "bigfile" then
		local big = vim.b.bigfile_search
		if not big or (big.total or 0) == 0 then
			return ""
		end
		local total = big.truncated and (tostring(big.total) .. "+") or tostring(big.total)
		return wrap_highlight("StatusLineSection", string.format(" [%d/%s] ", big.current or 0, total))
	end
	if vim.v.hlsearch == 0 then
		return ""
	end
	local ok, result = pcall(vim.fn.searchcount, { maxcount = 999, timeout = 50 })
	if not ok or not result or (result.total or 0) == 0 then
		return ""
	end
	local current = result.current or 0
	local total = result.incomplete == 1 and "?" or tostring(result.total)
	return wrap_highlight("StatusLineSection", string.format(" [%d/%s] ", current, total))
end

local function build_diff_segment()
	local summary = vim.b.differentiator_summary
	if not summary then
		return ""
	end
	local parts = {}
	if (summary.add or 0) > 0 then
		table.insert(parts, wrap_highlight("StatusLineDiffAdd", "+" .. summary.add))
	end
	if (summary.change or 0) > 0 then
		table.insert(parts, wrap_highlight("StatusLineDiffChange", "~" .. summary.change))
	end
	if (summary.delete or 0) > 0 then
		table.insert(parts, wrap_highlight("StatusLineDiffDelete", "-" .. summary.delete))
	end
	if #parts == 0 then
		return ""
	end
	return " " .. table.concat(parts, " ") .. " "
end

local function build_diagnostics_segment()
	local counts = vim.diagnostic.count(0)
	local severity_specs = {
		{ vim.diagnostic.severity.ERROR, "", "StatusLineDiagError" },
		{ vim.diagnostic.severity.WARN, "", "StatusLineDiagWarn" },
		{ vim.diagnostic.severity.INFO, "", "StatusLineDiagInfo" },
		{ vim.diagnostic.severity.HINT, "󰌶", "StatusLineDiagHint" },
	}
	local parts = {}
	for _, spec in ipairs(severity_specs) do
		local count = counts[spec[1]] or 0
		if count > 0 then
			table.insert(parts, wrap_highlight(spec[3], spec[2] .. " " .. count))
		end
	end
	if #parts == 0 then
		return ""
	end
	return " " .. table.concat(parts, " ") .. " "
end

local function build_lsp_segment()
	if not package.loaded["vim.lsp"] then
		return ""
	end
	local clients = vim.lsp.get_clients({ bufnr = 0 })
	if #clients == 0 then
		return ""
	end
	local frame_index = math.floor(vim.uv.hrtime() / 1e8) % #spinner_frames + 1
	local parts = {}
	for _, client in ipairs(clients) do
		local status_icon = active_lsp_progress[client.id] and spinner_frames[frame_index] or "✓"
		table.insert(parts, client.name .. " " .. status_icon)
	end
	return " " .. table.concat(parts, " ")
end

local function resolve_icon_highlight(source_group)
	if not source_group or source_group == "" then
		return "StatusLineSection"
	end
	local cached_group = "StatusLineFtIcon_" .. source_group:gsub("[^%w_]", "_")
	if not filetype_icon_highlight_cache[cached_group] then
		local source_highlight = vim.api.nvim_get_hl(0, { name = source_group, link = false })
		local section_highlight = vim.api.nvim_get_hl(0, { name = "StatusLineSection", link = false })
		vim.api.nvim_set_hl(0, cached_group, {
			fg = source_highlight.fg or section_highlight.fg,
			bg = section_highlight.bg,
		})
		filetype_icon_highlight_cache[cached_group] = true
	end
	return cached_group
end

local function build_filetype_segment()
	local filetype = vim.bo.filetype
	if filetype == "" then
		return ""
	end
	local ok, mini_icons = pcall(require, "mini.icons")
	if ok then
		local icon, icon_group = mini_icons.get("filetype", filetype)
		if icon and icon ~= "" then
			return wrap_highlight(resolve_icon_highlight(icon_group), icon)
				.. wrap_highlight("StatusLineSection", " " .. filetype)
		end
	end
	return filetype
end

local function build_db_segment()
	local db = package.loaded["databased"]
	if not db or not db.get_status then
		return ""
	end
	local status = db.get_status()
	if not status then
		return ""
	end

	local parts = {
		wrap_highlight("StatusLineDbIcon", status.icon) .. " " .. wrap_highlight("StatusLineDbName", status.name),
	}
	if status.size_label then
		table.insert(parts, wrap_highlight("StatusLineDbMeta", status.size_label))
	end
	if status.table_count then
		table.insert(
			parts,
			wrap_highlight("StatusLineDbMeta", string.format("%d %s", status.table_count, status.table_count == 1 and "tbl" or "tbls"))
		)
	end
	if status.running then
		local spinner = status.spinner_frame or "⠋"
		local running_text = status.running_elapsed and (spinner .. " " .. status.running_elapsed) or (spinner .. " running")
		table.insert(parts, wrap_highlight("StatusLineDbRunning", running_text))
	elseif status.last_summary then
		local summary_group = status.last_ok and "StatusLineDbOk" or "StatusLineDbError"
		table.insert(parts, wrap_highlight(summary_group, status.last_summary))
	end

	return wrap_highlight("StatusLine", "  ") .. table.concat(parts, wrap_highlight("StatusLineDbMeta", " · ")) .. " "
end

function M.render()
	local left = build_mode_segment() .. build_searchcount_segment() .. build_db_segment()
	local spacer = wrap_highlight("StatusLine", "%=")
	local right_status = build_diff_segment() .. build_diagnostics_segment()

	local metadata_parts = {}
	local lsp_text = build_lsp_segment()
	if lsp_text ~= "" then
		table.insert(metadata_parts, lsp_text)
	end
	local filetype_text = build_filetype_segment()
	if filetype_text ~= "" then
		table.insert(metadata_parts, filetype_text)
	end

	local location = wrap_highlight("StatusLineSection", " %l:%c ")
	local metadata = #metadata_parts > 0
			and wrap_highlight("StatusLineSection", " " .. table.concat(metadata_parts, "  ") .. " ")
		or ""

	return left .. spacer .. right_status .. location .. metadata
end

function M.setup()
	vim.o.laststatus = 3
	vim.o.statusline = "%!v:lua.require('modules.statusline').render()"

	local augroup = vim.api.nvim_create_augroup("custom_statusline", { clear = true })

	vim.api.nvim_create_autocmd("ColorScheme", {
		group = augroup,
		callback = function()
			filetype_icon_highlight_cache = {}
		end,
	})

	vim.api.nvim_create_autocmd("LspProgress", {
		group = augroup,
		callback = function(event)
			local value = event.data and event.data.params and event.data.params.value
			if not value then
				return
			end
			if value.kind == "end" then
				active_lsp_progress[event.data.client_id] = nil
			else
				active_lsp_progress[event.data.client_id] = true
			end
			vim.cmd.redrawstatus()
		end,
	})

	vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach", "DiagnosticChanged" }, {
		group = augroup,
		callback = function()
			vim.cmd.redrawstatus()
		end,
	})
end

return M
