-- Native Neovim 0.12 LSP setup (zero LSP plugins; binaries managed by `mise`).
-- Auto-discovers every `nvim/.config/nvim/lsp/*.lua` file by filename and
-- enables any server whose binary exists on `$PATH`.

-- =============================================================================
-- Configuration
-- =============================================================================

local comment_prefixes = {
	python = "#",
	lua = "--",
	javascript = "//",
	typescript = "//",
	javascriptreact = "//",
	typescriptreact = "//",
	jsx = "//",
	tsx = "//",
}

local hover_kind_labels = {
	["function"] = true,
	method = true,
	class = true,
	variable = true,
	parameter = true,
	constant = true,
	property = true,
	field = true,
	module = true,
	type = true,
	interface = true,
	enum = true,
	alias = true,
	import = true,
	["local"] = true,
}

-- =============================================================================
-- Helper Functions
-- =============================================================================

local function is_python_def_line(text)
	return text:match("^%s*def%s+") ~= nil or text:match("^%s*async%s+def%s+") ~= nil
end

local function format_hover_markdown(contents)
	local lines = vim.split(table.concat(contents, "\n"), "\n")
	local formatted = {}
	local active_language = nil
	local active_comment_prefix = nil
	local has_python_def = false

	for _, line in ipairs(lines) do
		local fence_language = line:match("^```+%s*([%w_]+)%s*$")
		if fence_language then
			active_language = fence_language
			active_comment_prefix = comment_prefixes[fence_language]
			has_python_def = false
			table.insert(formatted, line)
		elseif line:match("^```+%s*$") then
			-- Python Treesitter needs `: ...` (valid .pyi stub syntax) to parse `def` as `@function`.
			if active_language == "python" and has_python_def and #formatted > 0 then
				local last_line = formatted[#formatted]
				if not last_line:match(":%s*$") and not last_line:match(":%s*%.%.%.%s*$") then
					formatted[#formatted] = last_line .. ": ..."
				end
			end
			active_language = nil
			active_comment_prefix = nil
			has_python_def = false
			table.insert(formatted, line)
		elseif active_comment_prefix then
			local kind, signature = line:match("^%(([%a_]+)%)%s+(.+)$")
			if kind and hover_kind_labels[kind] then
				table.insert(formatted, active_comment_prefix .. " (" .. kind .. ")")
				table.insert(formatted, signature)
				if active_language == "python" and is_python_def_line(signature) then
					has_python_def = true
				end
			else
				table.insert(formatted, line)
				if active_language == "python" and is_python_def_line(line) then
					has_python_def = true
				end
			end
		else
			table.insert(formatted, line)
		end
	end

	return formatted
end

local function install_hover_formatter()
	local original_open_floating_preview = vim.lsp.util.open_floating_preview
	---@diagnostic disable-next-line: duplicate-set-field
	vim.lsp.util.open_floating_preview = function(contents, syntax, opts, ...)
		if syntax == "markdown" and type(contents) == "table" then
			contents = format_hover_markdown(contents)
		end
		return original_open_floating_preview(contents, syntax, opts, ...)
	end
end

local function discover_language_servers()
	local lsp_directory = vim.fn.stdpath("config") .. "/lsp"
	local server_names = {}
	for _, filepath in ipairs(vim.fn.glob(lsp_directory .. "/*.lua", false, true)) do
		table.insert(server_names, vim.fn.fnamemodify(filepath, ":t:r"))
	end
	table.sort(server_names)
	return server_names
end

local function resolve_server_binary(server_name)
	local server_config = vim.lsp.config[server_name]
	local command = server_config and server_config.cmd
	if type(command) == "table" then
		return command[1]
	end
	return nil
end

local function enable_installed_servers(server_names)
	for _, server_name in ipairs(server_names) do
		local binary = resolve_server_binary(server_name)
		if not binary or vim.fn.executable(binary) == 1 then
			vim.lsp.enable(server_name)
		end
	end
end

local function report_server_status()
	local lines = {}
	for _, server_name in ipairs(discover_language_servers()) do
		local binary = resolve_server_binary(server_name)
		if not binary then
			table.insert(lines, string.format("? %-14s (no cmd defined)", server_name))
		elseif vim.fn.executable(binary) == 1 then
			table.insert(lines, string.format("✓ %-14s %s", server_name, vim.fn.exepath(binary)))
		else
			table.insert(lines, string.format("✗ %-14s missing: %s", server_name, binary))
		end
	end
	vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO, { title = "LSP Servers" })
end

local function register_lsp_commands()
	vim.api.nvim_create_user_command("LspCheck", report_server_status, {
		desc = "Check which configured LSP server binaries are installed on PATH",
	})
end

-- =============================================================================
-- Apply
-- =============================================================================

install_hover_formatter()
enable_installed_servers(discover_language_servers())
register_lsp_commands()
