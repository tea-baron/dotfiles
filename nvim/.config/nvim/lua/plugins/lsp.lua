-- LSP setup: Mason stays temporarily until we migrate binaries to `mise`.
-- Servers installed outside Mason (nim, C, Swift) are enabled directly via
-- native `vim.lsp.enable()`.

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

install_hover_formatter()

require("mason").setup()
require("mason-lspconfig").setup({
	ensure_installed = {
		-- Python
		"basedpyright",
		-- JS/Web ecosystem
		"html",
		"ts_ls",
		"lua_ls",
		"svelte",
		"cssls",
		"jsonls",
		-- DevOps / Scripting
		"dockerls",
		"vimls",
		"yamlls",
		"bashls",
		-- JVM
		"kotlin_lsp",
	},
})

-- Native servers outside Mason (guarded so missing tools don't error)
local native_servers = {
	{ name = "nim_langserver", bin = "nimlangserver" },
	{ name = "clangd", bin = "clangd" },
	{ name = "sourcekit", bin = "sourcekit-lsp" },
}
for _, server in ipairs(native_servers) do
	if vim.fn.executable(server.bin) == 1 then
		vim.lsp.enable(server.name)
	end
end
