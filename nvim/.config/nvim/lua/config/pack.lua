-- Native Neovim 0.12 plugin management via `vim.pack`.
-- Lockfile lives at `~/.config/nvim/nvim-pack-lock.json` (tracked in dotfiles).

-- =============================================================================
-- Helper Functions
-- =============================================================================

local function resolve_github_url(repository)
	return "https://github.com/" .. repository
end

local function build_pack_specs(manifest)
	local specs = {}
	for _, entry in ipairs(manifest) do
		table.insert(specs, {
			src = resolve_github_url(entry.repo),
			version = entry.version,
		})
	end
	return specs
end

local function load_plugin_configs(manifest)
	for _, entry in ipairs(manifest) do
		if entry.config then
			require(entry.config)
		end
	end
end

local function handle_pack_changed(event)
	local plugin_name = event.data.spec.name
	local change_kind = event.data.kind
	local should_update_parsers = plugin_name == "nvim-treesitter"
		and (change_kind == "install" or change_kind == "update")

	if should_update_parsers then
		if not event.data.active then
			vim.cmd.packadd("nvim-treesitter")
		end
		pcall(function()
			vim.cmd("TSUpdate")
		end)
	end
end

local function register_pack_hooks()
	vim.api.nvim_create_autocmd("PackChanged", {
		group = vim.api.nvim_create_augroup("pack_hooks", { clear = true }),
		callback = handle_pack_changed,
	})
end

local function update_plugins()
	vim.pack.update()
end

local function remove_inactive_plugins()
	local inactive_names = vim.iter(vim.pack.get())
		:filter(function(plugin)
			return not plugin.active
		end)
		:map(function(plugin)
			return plugin.spec.name
		end)
		:totable()

	if #inactive_names == 0 then
		vim.notify("No unused plugins to remove", vim.log.levels.INFO)
		return
	end

	vim.pack.del(inactive_names)
	vim.notify("Removed: " .. table.concat(inactive_names, ", "), vim.log.levels.INFO)
end

local function register_pack_commands()
	vim.api.nvim_create_user_command("PackUpdate", update_plugins, {
		desc = "Update vim.pack plugins",
	})
	vim.api.nvim_create_user_command("PackClean", remove_inactive_plugins, {
		desc = "Remove inactive vim.pack plugins from disk",
	})
end

-- =============================================================================
-- Plugin Manifest (Single source of truth: install + load order)
-- =============================================================================

local plugin_manifest = {
	-- Core UI & utilities
	{ repo = "nvim-mini/mini.nvim", config = "plugins.mini" },
	{ repo = "folke/snacks.nvim", config = "plugins.snacks" },
	{ repo = "folke/which-key.nvim", config = "plugins.which-key" },
	{ repo = "mrjones2014/smart-splits.nvim", version = "v2.1.1-final", config = "plugins.smart-splits" },

	-- Syntax, completion & formatting
	{ repo = "nvim-treesitter/nvim-treesitter", version = "main", config = "plugins.treesitter" },
	{ repo = "saghen/blink.cmp", version = vim.version.range("1.*"), config = "plugins.blink" },
	{ repo = "stevearc/conform.nvim", config = "plugins.conform" },

	-- Editing & navigation
	{ repo = "windwp/nvim-autopairs" },
	{ repo = "windwp/nvim-ts-autotag", config = "plugins.pairs" },
	{ repo = "Wansmer/treesj", config = "plugins.treesj" },
	{ repo = "chrisgrieser/nvim-rip-substitute", config = "plugins.rip-substitute" },
	{ repo = "folke/flash.nvim", config = "plugins.flash" },
	{ repo = "jake-stewart/multicursor.nvim", config = "plugins.multicursor" },

	-- HTTP client
	{ repo = "mistweaverco/kulala.nvim", config = "plugins.rest" },

	-- Git (temporary until custom difftastic module replaces it)
	{ repo = "akinsho/git-conflict.nvim", config = "plugins.git" },

	-- LSP (mason + mason-lspconfig stay temporarily until mise migration)
	{ repo = "neovim/nvim-lspconfig" },
	{ repo = "mason-org/mason.nvim" },
	{ repo = "mason-org/mason-lspconfig.nvim", config = "plugins.lsp" },
}

-- =============================================================================
-- Apply
-- =============================================================================

register_pack_hooks()
vim.pack.add(build_pack_specs(plugin_manifest))
register_pack_commands()
load_plugin_configs(plugin_manifest)
