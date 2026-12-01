-- Zero-dependency large-file handler with live debounced async `rg` search.
-- Disables heavy buffer/window features before bytes load (`BufReadPre`), keeps
-- bounded regex syntax highlighting (`synmaxcol = 240`), and backs the native
-- `/` / `?` command line with background `rg` + O(1) viewport-only highlights.

local M = {}

local NS = vim.api.nvim_create_namespace("custom_bigfile_search")
local AUGROUP = vim.api.nvim_create_augroup("custom_bigfile", { clear = true })
local CMDLINE_AUGROUP = vim.api.nvim_create_augroup("custom_bigfile_cmdline", { clear = true })

local defaults = {
	size = 2 * 1024 * 1024, -- 2 MB
	line_length = 5000, -- average line length (catches minified files)
	max_matches = 20000, -- cap cached hits so broad queries stay instant
	debounce_ms = 100, -- live search debounce delay
	notify = true,
}

local config = vim.deepcopy(defaults)

---@class BigfileMatch
---@field lnum integer 1-based line number
---@field col integer 0-based byte column
---@field len integer byte length of matched text

---@class BigfileSearchState
---@field pattern string
---@field fixed boolean
---@field direction 1|-1
---@field matches BigfileMatch[]
---@field by_line table<integer, BigfileMatch[]>
---@field current integer
---@field truncated boolean
---@field remainder string
---@field proc vim.SystemObj|nil

---@type table<integer, BigfileSearchState>
local search_state = {}
local saved_incsearch = nil
local matchparen_disabled = false

-- =============================================================================
-- Small Helpers
-- =============================================================================

local function format_size(bytes)
	if bytes >= 1024 * 1024 then
		return string.format("%.1f MB", bytes / (1024 * 1024))
	end
	return string.format("%.0f KB", bytes / 1024)
end

local function stop_timer(timer)
	if not timer then
		return
	end
	pcall(function()
		timer:stop()
		timer:close()
	end)
end

local function start_debounce(delay_ms, on_fire)
	local timer = vim.uv.new_timer()
	if not timer then
		on_fire(nil)
		return nil
	end
	timer:start(delay_ms, 0, function()
		vim.schedule(function()
			stop_timer(timer)
			on_fire(timer)
		end)
	end)
	return timer
end

local function can_rg_search(buf)
	local filepath = vim.api.nvim_buf_get_name(buf)
	if vim.bo[buf].modified or filepath == "" or vim.fn.filereadable(filepath) == 0 then
		return false, ""
	end
	return vim.fn.executable("rg") == 1, filepath
end

local function parse_pattern(raw, force_fixed)
	if not force_fixed and vim.startswith(raw, "\\V") then
		return raw:sub(3), true
	end
	return raw, force_fixed == true
end

local function cancel_active_search(buf)
	local st = search_state[buf]
	if st and st.proc then
		pcall(st.proc.kill, st.proc, "sigterm")
		st.proc = nil
	end
end

local function sync_statusline(buf)
	if not vim.api.nvim_buf_is_valid(buf) then
		return
	end
	local st = search_state[buf]
	if not st or #st.matches == 0 then
		vim.b[buf].bigfile_search = nil
	else
		vim.b[buf].bigfile_search = {
			current = st.current,
			total = #st.matches,
			truncated = st.truncated,
		}
	end
	vim.cmd.redrawstatus()
end

local function clear_search(buf)
	cancel_active_search(buf)
	search_state[buf] = nil
	sync_statusline(buf)
	vim.cmd("nohlsearch")
	vim.cmd.redraw()
end

local function restore_win_view(win, buf, view)
	if not vim.api.nvim_win_is_valid(win) or vim.api.nvim_win_get_buf(win) ~= buf then
		return
	end
	vim.api.nvim_win_call(win, function()
		vim.fn.winrestview(view)
	end)
end

-- =============================================================================
-- Async `rg` Search & Navigation
-- =============================================================================

local function find_nearest_index(matches, lnum, col, direction)
	local lo, hi = 1, #matches
	local first_ge = #matches + 1
	while lo <= hi do
		local mid = math.floor((lo + hi) / 2)
		local m = matches[mid]
		if m.lnum > lnum or (m.lnum == lnum and m.col >= col) then
			first_ge = mid
			hi = mid - 1
		else
			lo = mid + 1
		end
	end
	if direction == 1 then
		return first_ge <= #matches and first_ge or 1
	end
	return first_ge > 1 and (first_ge - 1) or #matches
end

local function jump_to_match(buf, index, win)
	local st = search_state[buf]
	if not st or #st.matches == 0 then
		return
	end
	local target_win = win or vim.api.nvim_get_current_win()
	if not vim.api.nvim_win_is_valid(target_win) or vim.api.nvim_win_get_buf(target_win) ~= buf then
		return
	end
	local wrapped = ((index - 1) % #st.matches) + 1
	st.current = wrapped
	local m = st.matches[wrapped]
	local target_line = math.max(1, math.min(m.lnum, vim.api.nvim_buf_line_count(buf)))
	vim.api.nvim_win_call(target_win, function()
		vim.api.nvim_win_set_cursor(target_win, { target_line, m.col })
		vim.cmd("normal! zz")
	end)
	sync_statusline(buf)
	vim.cmd.redraw()
end

local function step_match(buf, step_dir)
	local st = search_state[buf]
	if not st or #st.matches == 0 or vim.bo[buf].modified then
		local key = step_dir == 1 and "n" or "N"
		local count = vim.v.count > 0 and tostring(vim.v.count) or ""
		vim.api.nvim_feedkeys(count .. key, "n", false)
		return
	end
	local delta = (st.direction * step_dir) * math.max(1, vim.v.count1)
	jump_to_match(buf, st.current + delta)
end

local function append_rg_line(st, raw)
	local lnum_s, col_s, text = raw:match("^(%d+):(%d+):(.*)$")
	if not lnum_s then
		return
	end
	local lnum = tonumber(lnum_s)
	local col = math.max(0, tonumber(col_s) - 1)
	local match = { lnum = lnum, col = col, len = math.max(1, #text) }
	st.matches[#st.matches + 1] = match
	local bucket = st.by_line[lnum]
	if bucket then
		bucket[#bucket + 1] = match
	else
		st.by_line[lnum] = { match }
	end
end

local function consume_rg_chunk(buf, st, chunk)
	if st.truncated or not chunk or search_state[buf] ~= st then
		return
	end
	local data = st.remainder .. chunk
	local start_idx = 1
	while true do
		local nl = data:find("\n", start_idx, true)
		if not nl then
			st.remainder = data:sub(start_idx)
			return
		end
		append_rg_line(st, data:sub(start_idx, nl - 1))
		start_idx = nl + 1
		if #st.matches >= config.max_matches then
			st.truncated = true
			if st.proc then
				pcall(st.proc.kill, st.proc, "sigterm")
			end
			return
		end
	end
end

local function finish_rg_search(buf, st, res, started_at, opts)
	if not vim.api.nvim_buf_is_valid(buf) or search_state[buf] ~= st then
		return
	end
	st.proc = nil
	if not st.truncated and st.remainder ~= "" then
		append_rg_line(st, st.remainder)
		st.remainder = ""
	end

	if not st.truncated and res.code == 2 then
		search_state[buf] = nil
		sync_statusline(buf)
		if not opts.live then
			vim.notify("Bigfile search error: " .. vim.trim(res.stderr or "rg failed"), vim.log.levels.WARN)
		end
		return
	end

	if #st.matches == 0 then
		search_state[buf] = nil
		sync_statusline(buf)
		if opts.on_empty then
			opts.on_empty()
		end
		vim.cmd.redraw()
		if not opts.live then
			vim.notify("Pattern not found: " .. st.pattern, vim.log.levels.INFO)
		end
		return
	end

	local win = opts.target_win or vim.api.nvim_get_current_win()
	if not vim.api.nvim_win_is_valid(win) or vim.api.nvim_win_get_buf(win) ~= buf then
		st.current = 1
		sync_statusline(buf)
		return
	end

	local anchor = opts.anchor or vim.api.nvim_win_get_cursor(win)
	local idx = find_nearest_index(st.matches, anchor[1], anchor[2], st.direction)
	jump_to_match(buf, idx, win)

	if st.truncated and not opts.live then
		local elapsed_ms = (vim.uv.hrtime() - started_at) / 1e6
		vim.notify(string.format("Bigfile rg: capped at %d+ matches (%.0f ms)", #st.matches, elapsed_ms))
	end
end

local function build_rg_command(pattern, filepath, fixed, word)
	local cmd = {
		"rg",
		"--line-number",
		"--column",
		"--only-matching",
		"--no-filename",
		"--no-heading",
		"--color=never",
		"--smart-case",
	}
	if fixed then
		cmd[#cmd + 1] = "--fixed-strings"
	end
	if word then
		cmd[#cmd + 1] = "--word-regexp"
	end
	cmd[#cmd + 1] = "--"
	cmd[#cmd + 1] = pattern
	cmd[#cmd + 1] = filepath
	return cmd
end

local function run_rg_search(buf, raw_pattern, direction, opts)
	opts = opts or {}
	local ok, filepath = can_rg_search(buf)
	if not ok then
		return
	end

	local pattern, fixed = parse_pattern(raw_pattern, opts.fixed)
	if pattern == "" then
		return
	end

	cancel_active_search(buf)
	local st = {
		pattern = pattern,
		fixed = fixed,
		direction = direction,
		matches = {},
		by_line = {},
		current = 0,
		truncated = false,
		remainder = "",
		proc = nil,
	}
	search_state[buf] = st

	local started_at = vim.uv.hrtime()
	local cmd = build_rg_command(pattern, filepath, fixed, opts.word)
	st.proc = vim.system(cmd, {
		text = false,
		stdout = function(_, chunk)
			consume_rg_chunk(buf, st, chunk)
		end,
	}, function(res)
		vim.schedule(function()
			finish_rg_search(buf, st, res, started_at, opts)
		end)
	end)
end

local function prompt_live_search(buf, direction)
	if not can_rg_search(buf) then
		vim.api.nvim_feedkeys(direction == 1 and "/" or "?", "n", false)
		return
	end

	local target_win = vim.api.nvim_get_current_win()
	local saved_view = vim.api.nvim_win_call(target_win, vim.fn.winsaveview)
	local anchor = { saved_view.lnum, saved_view.col }
	local prev_state = search_state[buf]
	local active = true
	local timer = nil

	local function reset_live_preview()
		cancel_active_search(buf)
		search_state[buf] = nil
		sync_statusline(buf)
		restore_win_view(target_win, buf, saved_view)
		vim.cmd.redraw()
	end

	local function trigger_live(pattern)
		if not active then
			return
		end
		if pattern == "" then
			reset_live_preview()
			return
		end
		run_rg_search(buf, pattern, direction, {
			live = true,
			target_win = target_win,
			anchor = anchor,
			on_empty = function()
				restore_win_view(target_win, buf, saved_view)
			end,
		})
	end

	local function on_cmdline_changed()
		if not active then
			return
		end
		local pattern = vim.fn.getcmdline()
		stop_timer(timer)
		timer = nil
		if pattern == "" then
			trigger_live("")
			return
		end
		timer = start_debounce(config.debounce_ms, function(fired)
			if active and (fired == nil or timer == fired) then
				timer = nil
				trigger_live(pattern)
			end
		end)
	end

	vim.api.nvim_clear_autocmds({ group = CMDLINE_AUGROUP })
	vim.api.nvim_create_autocmd("CmdlineChanged", {
		group = CMDLINE_AUGROUP,
		pattern = "@",
		callback = on_cmdline_changed,
	})

	local ok, result = pcall(vim.fn.input, {
		prompt = direction == 1 and "/" or "?",
		cancelreturn = "\0",
	})

	active = false
	stop_timer(timer)
	timer = nil
	vim.api.nvim_clear_autocmds({ group = CMDLINE_AUGROUP })

	if not ok or result == "\0" or result == "" then
		cancel_active_search(buf)
		search_state[buf] = prev_state
		sync_statusline(buf)
		restore_win_view(target_win, buf, saved_view)
		vim.cmd.redraw()
		return
	end

	local effective, is_fixed = parse_pattern(result, false)
	local st = search_state[buf]
	if st and st.proc == nil and st.pattern == effective and st.fixed == is_fixed then
		return
	end
	run_rg_search(buf, result, direction, { target_win = target_win, anchor = anchor })
end

local function search_word_under_cursor(buf)
	if not can_rg_search(buf) then
		vim.api.nvim_feedkeys("*", "n", false)
		return
	end
	local word = vim.fn.expand("<cword>")
	if word ~= "" then
		run_rg_search(buf, word, 1, { fixed = true, word = true })
	end
end

-- =============================================================================
-- Buffer / Window Lifecycle & Viewport Highlights
-- =============================================================================

local function apply_bigfile_window_opts(win)
	if not vim.api.nvim_win_is_valid(win) then
		return
	end
	vim.wo[win].foldmethod = "manual"
	vim.wo[win].foldenable = false
	vim.wo[win].statuscolumn = ""
	vim.wo[win].signcolumn = "no"
	vim.wo[win].relativenumber = false
	vim.wo[win].cursorline = false
	vim.wo[win].conceallevel = 0
	vim.wo[win].wrap = false
end

local function apply_bigfile_buffer_opts(buf)
	vim.bo[buf].swapfile = false
	vim.bo[buf].undofile = false
	vim.bo[buf].modeline = false
	vim.bo[buf].synmaxcol = 240

	vim.b[buf].bigfile = true
	vim.b[buf].completion = false
	vim.b[buf].snacks_scroll = false
	vim.b[buf].snacks_indent = false
	vim.b[buf].snacks_animate = false
	vim.b[buf].snacks_words = false
	vim.b[buf].minianimate_disable = true
	vim.b[buf].minihipatterns_disable = true
end

local function enable_bounded_syntax(buf, ft)
	if not vim.api.nvim_buf_is_valid(buf) then
		return
	end
	if ft == "" or ft == "bigfile" then
		vim.bo[buf].syntax = ""
		return
	end
	vim.bo[buf].syntax = ft
	vim.api.nvim_buf_call(buf, function()
		pcall(vim.cmd, "syntax sync minlines=10 maxlines=40")
	end)
end

local function bind_bigfile_keymaps(buf)
	local function map(lhs, rhs, desc)
		vim.keymap.set("n", lhs, rhs, { buffer = buf, silent = true, nowait = true, desc = desc })
	end
	map("/", function()
		prompt_live_search(buf, 1)
	end, "Live search bigfile forward (async rg)")
	map("?", function()
		prompt_live_search(buf, -1)
	end, "Live search bigfile backward (async rg)")
	map("*", function()
		search_word_under_cursor(buf)
	end, "Search word in bigfile (async rg)")
	map("n", function()
		step_match(buf, 1)
	end, "Next bigfile match")
	map("N", function()
		step_match(buf, -1)
	end, "Previous bigfile match")
	map("<Esc>", function()
		clear_search(buf)
	end, "Clear bigfile search highlights")
	map("g/", "/", "Native Vim search in bigfile")
end

local function enter_bigfile_globals()
	if saved_incsearch == nil then
		saved_incsearch = vim.o.incsearch
		vim.o.incsearch = false
	end
	if not matchparen_disabled and vim.fn.exists(":NoMatchParen") ~= 0 then
		pcall(vim.cmd, "NoMatchParen")
		matchparen_disabled = true
	end
end

local function restore_bigfile_globals()
	if saved_incsearch ~= nil then
		vim.o.incsearch = saved_incsearch
		saved_incsearch = nil
	end
	if matchparen_disabled and vim.fn.exists(":DoMatchParen") ~= 0 then
		pcall(vim.cmd, "DoMatchParen")
		matchparen_disabled = false
	end
end

local function has_active_highlights(_, _, buf)
	local st = search_state[buf]
	return st ~= nil and #st.matches > 0 and not vim.bo[buf].modified
end

local function highlight_visible_line(_, _, buf, row)
	local st = search_state[buf]
	local bucket = st and st.by_line[row + 1]
	if not bucket then
		return
	end
	local active = st.matches[st.current]
	for _, m in ipairs(bucket) do
		local hl = (active and active.lnum == m.lnum and active.col == m.col) and "CurSearch" or "Search"
		vim.api.nvim_buf_set_extmark(buf, NS, row, m.col, {
			end_col = m.col + m.len,
			hl_group = hl,
			priority = 250,
			ephemeral = true,
			strict = false,
		})
	end
end

local function detect_bigfile_filetype(path, buf)
	if not path or not buf or vim.bo[buf].filetype == "bigfile" then
		return
	end
	if path ~= vim.fs.normalize(vim.api.nvim_buf_get_name(buf)) then
		return
	end
	local size = vim.fn.getfsize(path)
	if size <= 0 then
		return
	end
	if size >= config.size then
		return "bigfile"
	end
	local lines = math.max(1, vim.api.nvim_buf_line_count(buf))
	return (size - lines) / lines > config.line_length and "bigfile" or nil
end

local function on_bigfile_filetype(ev)
	apply_bigfile_buffer_opts(ev.buf)
	apply_bigfile_window_opts(vim.api.nvim_get_current_win())
	bind_bigfile_keymaps(ev.buf)
	enter_bigfile_globals()

	local ft = vim.filetype.match({ buf = ev.buf }) or ""
	vim.schedule(function()
		enable_bounded_syntax(ev.buf, ft)
	end)

	if not config.notify then
		return
	end
	local size = vim.fn.getfsize(vim.api.nvim_buf_get_name(ev.buf))
	local label = size > 0 and (" (" .. format_size(size) .. ")") or ""
	vim.notify(
		string.format("Big file%s — heavy features disabled · / uses live async rg", label),
		vim.log.levels.INFO,
		{ title = "Bigfile" }
	)
end

-- =============================================================================
-- Public API
-- =============================================================================

function M.search(buf, pattern, direction)
	run_rg_search(buf, pattern, direction or 1)
end

function M.get_search_state(buf)
	return search_state[buf]
end

---@param opts? { size?: integer, line_length?: integer, max_matches?: integer, debounce_ms?: integer, notify?: boolean }
function M.setup(opts)
	config = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})

	vim.api.nvim_set_decoration_provider(NS, {
		on_win = has_active_highlights,
		on_line = highlight_visible_line,
	})

	vim.filetype.add({
		pattern = { [".*"] = { detect_bigfile_filetype } },
	})

	vim.api.nvim_create_autocmd("BufReadPre", {
		group = AUGROUP,
		callback = function(ev)
			local path = (ev.file and ev.file ~= "") and ev.file or vim.api.nvim_buf_get_name(ev.buf)
			if path == "" or vim.fn.getfsize(path) < config.size then
				return
			end
			apply_bigfile_buffer_opts(ev.buf)
			apply_bigfile_window_opts(vim.api.nvim_get_current_win())
		end,
	})

	vim.api.nvim_create_autocmd("FileType", {
		group = AUGROUP,
		pattern = "bigfile",
		callback = on_bigfile_filetype,
	})

	vim.api.nvim_create_autocmd("BufEnter", {
		group = AUGROUP,
		callback = function(ev)
			if vim.bo[ev.buf].filetype == "bigfile" then
				apply_bigfile_window_opts(vim.api.nvim_get_current_win())
				enter_bigfile_globals()
			else
				restore_bigfile_globals()
			end
		end,
	})

	vim.api.nvim_create_autocmd({ "BufWipeout", "BufUnload" }, {
		group = AUGROUP,
		callback = function(ev)
			cancel_active_search(ev.buf)
			search_state[ev.buf] = nil
		end,
	})
end

return M
