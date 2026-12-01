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
						border = "double",
						title = "{title} {live} {flags}",
						{ win = "input", height = 1, border = "bottom" },
						{ win = "list", border = "none" },
					},
					{ win = "preview", title = "{preview}", border = "double", width = 0.60 },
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
						border = "double",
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
	styles = {
		notification = {
			border = "double",
			wo = { wrap = true },
		},
		notification_history = {
			border = "double",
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
	{ "<leader>ft", search_todo_comments, desc = "Show todo comments" },
	{ "<leader>fx", open_picker("diagnostics_buffer"), desc = "Show buffer diagnostics" },
	{ "<leader>fX", open_picker("diagnostics"), desc = "Show all diagnostics" },
	{ "<leader>fe", open_file_explorer, desc = "Show file explorer" },
	{ "<leader>fj", open_picker("jumps"), desc = "Jump list" },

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
