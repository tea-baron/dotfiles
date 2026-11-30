-- For Expo React Native, discovers nested android/settings.gradle projects.
return {
	cmd = { "kotlin-lsp", "--stdio" },
	filetypes = { "kotlin" },
	root_dir = function(bufnr, on_dir)
		local filename = vim.api.nvim_buf_get_name(bufnr)

		local gradle_file = vim.fs.find({
			"settings.gradle",
			"settings.gradle.kts",
		}, {
			path = filename,
			upward = true,
			type = "file",
		})[1]
		if gradle_file then
			return on_dir(vim.fs.dirname(gradle_file))
		end

		-- Expo: walk up looking for a directory that contains android/settings.gradle
		local directory = vim.fs.dirname(filename)
		while directory and directory ~= "/" do
			local candidate = directory .. "/android/settings.gradle"
			if vim.uv.fs_stat(candidate) then
				return on_dir(directory .. "/android")
			end
			directory = vim.fs.dirname(directory)
		end
	end,
}
