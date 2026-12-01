local snacks = require("snacks")

local MAX_RECURSIVE_EXPAND_DIRS = 200

local function expand_directory_recursively(picker)
	local tree = require("snacks.explorer.tree")
	local actions = require("snacks.explorer.actions")
	local target_dir = picker:dir()
	if not target_dir then
		return
	end

	local root_node = tree:find(target_dir)
	if not root_node or not root_node.dir then
		return
	end

	local matches_filter = tree:filter(picker.opts)
	local expanded_count = 0
	local queue = { root_node }

	while #queue > 0 and expanded_count < MAX_RECURSIVE_EXPAND_DIRS do
		local current = table.remove(queue, 1)
		current.open = true
		tree:expand(current)
		expanded_count = expanded_count + 1

		for _, child in pairs(current.children) do
			if child.dir and matches_filter(child) then
				table.insert(queue, child)
			end
		end
	end

	if #queue > 0 then
		vim.notify(
			string.format("Stopped expanding after %d directories", MAX_RECURSIVE_EXPAND_DIRS),
			vim.log.levels.WARN
		)
	end
	actions.update(picker, { target = target_dir, refresh = true })
end

snacks.setup({
	bigfile = { enabled = false }, -- Replaced by native `modules.bigfile` (with async `rg` search)
	image = { enabled = true },
	statuscolumn = { enabled = true },
	words = { enabled = true },
	explorer = {
		enabled = true,
		replace_netrw = true,
		follow_file = true,
	},
	rename = { enabled = true },
	indent = {
		indent = {
			enabled = true,
			char = "┊",
			hl = "SnacksIndent",
		},
		animate = {
			enabled = true,
			style = "out",
			easing = "linear",
			duration = { step = 20, total = 1000 },
		},
		scope = {
			enabled = true,
			priority = 200,
			char = "╎",
			hl = "SnacksIndentScope",
		},
		chunk = {
			enabled = false,
			priority = 100,
			hl = "SnacksIndentChunk",
		},
	},
	picker = {
		enabled = true,
		layout = { preset = "default" },
		sources = {
			buffers = {
				nofile = true,
			},
			explorer = {
				hidden = true,
				ignored = false,
				exclude = { ".git" },
				actions = {
					explorer_expand_recursive = expand_directory_recursively,
				},
				win = {
					list = {
						keys = {
							["E"] = "explorer_expand_recursive",
						},
					},
				},
			},
		},
		layouts = {
			default = {
				layout = {
					box = "horizontal",
					width = 0.8,
					min_width = 120,
					height = 0.8,
					border = "none",
					{
						box = "vertical",
						border = "single",
						title = "{title} {live} {flags}",
						{ win = "input", height = 1, border = "bottom" },
						{ win = "list", border = "none" },
					},
					{ win = "preview", title = "{preview}", border = "single", width = 0.60 },
				},
			},
			left = {
				layout = {
					backdrop = false,
					width = 45,
					min_width = 40,
					height = 0,
					position = "left",
					border = "none",
					box = "vertical",
					{
						win = "input",
						height = 1,
						border = { "", "─", "", "", "", "─", "", "" },
						title = "{title} {live} {flags}",
						title_pos = "center",
					},
					{ win = "list", border = "none" },
					{ win = "preview", title = "{preview}", height = 0.4, border = "top" },
				},
			},
		},
		icons = {
			diagnostics = {
				Error = " ",
				Warn = " ",
				Hint = "󰌶 ",
				Info = " ",
			},
			files = {
				enabled = true,
				dir = " ",
				dir_open = " ",
				file = " ",
			},
			tree = {
				vertical = "│ ",
				middle = "│ ",
				last = "└╴",
			},
		},
	},
	notifier = {
		enabled = true,
		style = "compact",
		timeout = 3000,
	},
	scroll = { enabled = true },
	terminal = {
		win = {
			style = "terminal",
			backdrop = false,
			wo = {
				number = false,
				relativenumber = false,
				signcolumn = "no",
				statuscolumn = "",
				winhighlight = "Normal:SnacksTerminalNormal,NormalNC:SnacksTerminalNormal,FloatBorder:SnacksTerminalBorder",
			},
			keys = {
				-- Disable snacks' 200ms expr timer so global `<Esc><Esc>` in `config/keymaps.lua` handles it cleanly
				term_normal = false,
			},
		},
	},
	styles = {
		notification = {
			border = "single",
			wo = { wrap = true },
		},
		notification_history = {
			border = "single",
		},
	},
})

local register_keymaps = require("config.keymap_registry").register_keymaps

local function open_picker(picker_name)
	return function()
		snacks.picker[picker_name]()
	end
end

local function open_file_explorer()
	local db_explorers = snacks.picker.get({ source = "databased_explorer" })
	local closed_db_explorer = false
	for _, db_explorer in ipairs(db_explorers or {}) do
		if not db_explorer.closed then
			db_explorer:close()
			closed_db_explorer = true
		end
	end
	if closed_db_explorer then
		vim.schedule(function()
			snacks.picker.explorer()
		end)
	else
		snacks.picker.explorer()
	end
end

local extra_terminal_count = 10

local function toggle_terminal_slot(slot, win_opts)
	snacks.terminal.toggle(nil, {
		env = { SNACKS_TERM_SLOT = slot },
		win = win_opts,
	})
end

local function toggle_horizontal_terminal()
	toggle_terminal_slot("bottom", { position = "bottom", height = 0.35 })
end

local function toggle_vertical_terminal()
	toggle_terminal_slot("right", { position = "right", width = 0.42 })
end

local function toggle_floating_terminal()
	toggle_terminal_slot("float", {
		position = "float",
		backdrop = false,
		border = "single",
		width = 0.82,
		height = 0.78,
	})
end

local function open_new_terminal()
	extra_terminal_count = extra_terminal_count + 1
	snacks.terminal.open(nil, {
		count = extra_terminal_count,
		env = { SNACKS_TERM_SLOT = "split-" .. tostring(extra_terminal_count - 10) },
		win = { position = "bottom", height = 0.35 },
	})
end

local function toggle_current_or_bottom_terminal()
	local cur_buf = vim.api.nvim_get_current_buf()
	for _, term in ipairs(snacks.terminal.list()) do
		if term.buf == cur_buf then
			vim.cmd("stopinsert")
			vim.schedule(function()
				if term:win_valid() then
					term:hide()
				end
			end)
			return
		end
	end
	toggle_horizontal_terminal()
end

local function preview_terminal_buffer(ctx)
	ctx.preview:reset()
	local term = ctx.item and ctx.item.term
	if not term or not term:buf_valid() then
		ctx.preview:notify("Terminal closed", "warn")
		return
	end
	ctx.preview:set_title(ctx.item.title)
	local lines = vim.api.nvim_buf_get_lines(term.buf, 0, -1, false)
	local last = #lines
	while last > 1 and lines[last] == "" do
		last = last - 1
	end
	local first = math.max(1, last - 80)
	local tail = {}
	for i = first, last do
		tail[#tail + 1] = lines[i]
	end
	ctx.preview:set_lines(tail)
end

local function build_terminal_picker_items()
	local items = {}
	for idx, term in ipairs(snacks.terminal.list()) do
		if term:buf_valid() then
			local meta = vim.b[term.buf].snacks_terminal or {}
			local slot = (meta.env and meta.env.SNACKS_TERM_SLOT) or ("term-" .. tostring(meta.id or idx))
			local term_title = vim.b[term.buf].term_title or ""
			local cwd = vim.fn.fnamemodify(meta.cwd or vim.fn.getcwd(), ":~")
			local visible = term:win_valid()
			local label = term_title ~= "" and (slot .. " · " .. term_title) or slot
			items[#items + 1] = {
				idx = idx,
				text = label .. " " .. cwd,
				slot = slot,
				title = label,
				cwd = cwd,
				visible = visible,
				term = term,
			}
		end
	end
	return items
end

local function format_terminal_item(item)
	local state_hl = item.visible and "DiagnosticOk" or "Comment"
	local state_icon = item.visible and "● " or "○ "
	return {
		{ state_icon, state_hl },
		{ item.slot, "Title" },
		{ "  " .. item.title:gsub("^" .. vim.pesc(item.slot) .. "%s*·?%s*", ""), "Normal" },
		{ "  " .. item.cwd, "Comment" },
	}
end

local function open_terminals_picker()
	local initial = build_terminal_picker_items()
	if #initial == 0 then
		vim.notify("No active terminals (use <leader>th, <leader>tv, or <leader>tf)", vim.log.levels.INFO)
		return
	end
	snacks.picker({
		title = "Terminals",
		finder = build_terminal_picker_items,
		format = format_terminal_item,
		preview = preview_terminal_buffer,
		confirm = function(picker, item)
			picker:close()
			if item and item.term and item.term:buf_valid() then
				item.term:show()
				item.term:focus()
			end
		end,
		actions = {
			kill_terminal = function(picker, item)
				if item and item.term then
					item.term:close()
					picker:find()
				end
			end,
		},
		win = {
			input = {
				keys = {
					["<C-x>"] = { "kill_terminal", mode = { "i", "n" }, desc = "Kill terminal" },
				},
			},
			list = {
				keys = {
					["d"] = { "kill_terminal", desc = "Kill terminal" },
					["<C-x>"] = { "kill_terminal", desc = "Kill terminal" },
				},
			},
		},
	})
end

local function search_todo_comments()
	snacks.picker.grep({
		title = "TODOs",
		search = "\\b(TODO|FIXME|FIX|HACK|WARN|NOTE):",
		live = false,
	})
end

local function jump_next_reference()
	snacks.words.jump(vim.v.count1)
end

local function jump_previous_reference()
	snacks.words.jump(-vim.v.count1)
end

register_keymaps({
	-- Pickers & explorer
	{ "<leader><space>", open_picker("smart"), desc = "Smart find files" },
	{ "<leader>ff", open_picker("files"), desc = "Find files" },
	{ "<leader>fb", open_picker("buffers"), desc = "Show buffers" },
	{ "<leader>fs", open_picker("grep"), desc = "Search string in workspace" },
	{ "<leader>fn", open_picker("notifications"), desc = "Notification history" },
	{ "<leader>ft", open_terminals_picker, desc = "Show terminals" },
	{ "<leader>fT", search_todo_comments, desc = "Show todo comments" },
	{ "<leader>fx", open_picker("diagnostics_buffer"), desc = "Show buffer diagnostics" },
	{ "<leader>fX", open_picker("diagnostics"), desc = "Show all diagnostics" },
	{ "<leader>fe", open_file_explorer, desc = "Show file explorer" },
	{ "<leader>fj", open_picker("jumps"), desc = "Jump list" },

	-- Terminals (`<leader>t*` + `<C-/>`)
	{ "<leader>th", toggle_horizontal_terminal, desc = "Toggle horizontal terminal" },
	{ "<leader>tv", toggle_vertical_terminal, desc = "Toggle vertical terminal" },
	{ "<leader>tf", toggle_floating_terminal, desc = "Toggle floating terminal" },
	{ "<leader>tn", open_new_terminal, desc = "New terminal split" },
	{ "<C-/>", toggle_current_or_bottom_terminal, mode = { "n", "t" }, desc = "Toggle terminal" },
	{ "<C-_>", toggle_current_or_bottom_terminal, mode = { "n", "t" }, desc = "Toggle terminal" },

	-- Git pickers
	{ "<leader>gs", open_picker("git_status"), desc = "Git status (changed files)" },
	{ "<leader>gl", open_picker("git_log"), desc = "Git log" },
	{ "<leader>gd", open_picker("git_diff"), desc = "Git diff (hunks)" },
	{ "<leader>gf", open_picker("git_files"), desc = "Find git files" },

	-- LSP navigation (`<leader>c*` + `gd`/`gD`)
	{ "<leader>cr", open_picker("lsp_references"), desc = "References" },
	{ "<leader>cs", open_picker("lsp_symbols"), desc = "Document symbols" },
	{ "<leader>ci", open_picker("lsp_implementations"), desc = "Implementations" },
	{ "<leader>ct", open_picker("lsp_type_definitions"), desc = "Type definitions" },
	{ "gd", open_picker("lsp_definitions"), desc = "Goto definition" },
	{ "gD", open_picker("lsp_declarations"), desc = "Goto declaration" },

	-- Quickfix, undo & word references
	{ "<leader>qu", open_picker("undo"), desc = "Undo history" },
	{ "<leader>qq", open_picker("qflist"), desc = "Quickfix list" },
	{ "]]", jump_next_reference, desc = "Next reference" },
	{ "[[", jump_previous_reference, desc = "Prev reference" },
})
