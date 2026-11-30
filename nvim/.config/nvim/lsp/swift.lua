local function is_swift_root_marker(name)
	return name == "Package.swift"
		or name == "buildServer.json"
		or name == ".git"
		or name:match("%.xcodeproj$") ~= nil
		or name:match("%.xcworkspace$") ~= nil
end

return {
	cmd = { "sourcekit-lsp" },
	filetypes = { "swift", "objc", "objcpp" },
	root_dir = function(bufnr, on_dir)
		local filename = vim.api.nvim_buf_get_name(bufnr)
		local found = vim.fs.find(is_swift_root_marker, { path = filename, upward = true })[1]
		if found then
			on_dir(vim.fs.dirname(found))
		end
	end,
}
