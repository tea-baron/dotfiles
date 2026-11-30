require("conform").setup({
	formatters_by_ft = {
		lua = { "stylua" },
		javascript = { "prettier" },
		javascriptreact = { "prettier" },
		typescript = { "prettier" },
		typescriptreact = { "prettier" },
		html = { "prettier" },
		css = { "prettier" },
		scss = { "prettier" },
		markdown = { "prettier" },
		toml = { "prettier" },
		json = { "prettier" },
		sql = { "databased_sql" },
		mysql = { "databased_sql" },
		pgsql = { "databased_sql" },
		plsql = { "databased_sql" },
	},
	formatters = {
		databased_sql = {
			format = function(_, _, lines, callback)
				local db_config = require("databased.config")
				local db_sql = require("databased.sql")
				callback(nil, db_sql.format_lines(lines, db_config.options.format_line_length))
			end,
		},
		prettier = {
			prepend_args = {
				"--single-quote",
				"--jsx-single-quote=true",
			},
		},
	},
})
